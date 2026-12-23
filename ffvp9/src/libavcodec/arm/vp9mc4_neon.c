/*
 * Cheap motion compensation for VP9: the outer taps of the 8-tap filters are
 * folded into the inner four. Not bit exact, for decoders that are too slow.
 */
#include <arm_neon.h>
#include "libavutil/attributes.h"
#include "libavutil/mem.h"
#include "libavutil/mem_internal.h"
#include "libavcodec/vp9dsp.h"
#include "vp9mc4.h"

typedef struct Taps { uint8x8_t a, b, c, d; int neg; } Taps;

static av_always_inline Taps taps(const int16_t *f)
{
    int a = f[0] + f[1] + f[2], b = f[3], c = f[4], d = f[5] + f[6] + f[7];
    Taps t;
    t.neg = a < 0 || d < 0;
    if (t.neg) { // both outer taps need the same sign
        if (a > 0) { b += a; a = 0; }
        if (d > 0) { c += d; d = 0; }
        if (a + d == 0) t.neg = 0;
        a = -a; d = -d;
    }
    t.a = vdup_n_u8(a); t.b = vdup_n_u8(b); t.c = vdup_n_u8(c); t.d = vdup_n_u8(d);
    return t;
}

static av_always_inline uint8x8_t filt(uint8x8_t a, uint8x8_t b, uint8x8_t c, uint8x8_t d,
                                       const Taps *t, int neg)
{
    uint16x8_t s = vmlal_u8(vmull_u8(b, t->b), c, t->c);
    if (neg)
        s = vqsubq_u16(s, vmlal_u8(vmull_u8(a, t->a), d, t->d));
    else
        s = vmlal_u8(vmlal_u8(s, a, t->a), d, t->d);
    return vqrshrn_n_u16(s, 7);
}

static av_always_inline void put(uint8_t *dst, uint8x8_t v, int w, int avg)
{
    if (w == 4) {
        if (avg)
            v = vrhadd_u8(v, vreinterpret_u8_u32(vld1_dup_u32((const uint32_t *)dst)));
        vst1_lane_u32((uint32_t *)dst, vreinterpret_u32_u8(v), 0);
    } else {
        if (avg)
            v = vrhadd_u8(v, vld1_u8(dst));
        vst1_u8(dst, v);
    }
}

static av_always_inline void hor(uint8_t *dst, ptrdiff_t ds, const uint8_t *src, ptrdiff_t ss,
                                 int w, int h, const Taps *t, int neg, int avg)
{
    do {
        int x = 0;
        uint8x8_t p = vld1_u8(src - 1);
        do {
            uint8x8_t n = vld1_u8(src + x + 7);
            put(dst + x, filt(p, vext_u8(p, n, 1), vext_u8(p, n, 2), vext_u8(p, n, 3), t, neg), w, avg);
            p = n;
            x += 8;
        } while (x < w);
        __builtin_prefetch(src + 2 * ss);
        src += ss;
        dst += ds;
    } while (--h);
}

static av_always_inline void ver(uint8_t *dst, ptrdiff_t ds, const uint8_t *src, ptrdiff_t ss,
                                 int w, int h, const Taps *t, int neg, int avg)
{
    int x = 0;
    do {
        const uint8_t *s = src + x - ss;
        uint8_t *o = dst + x;
        int y = h;
        uint8x8_t a = vld1_u8(s), b = vld1_u8(s + ss), c = vld1_u8(s + 2 * ss), d;
        s += 3 * ss;
        do {
            d = vld1_u8(s); s += ss;
            put(o, filt(a, b, c, d, t, neg), w, avg); o += ds;
            a = vld1_u8(s); s += ss;
            put(o, filt(b, c, d, a, t, neg), w, avg); o += ds;
            b = vld1_u8(s); s += ss;
            put(o, filt(c, d, a, b, t, neg), w, avg); o += ds;
            c = vld1_u8(s); s += ss;
            put(o, filt(d, a, b, c, t, neg), w, avg); o += ds;
        } while (y -= 4);
        x += 8;
    } while (x < w);
}

static av_always_inline void mc(uint8_t *dst, ptrdiff_t ds, const uint8_t *src, ptrdiff_t ss,
                                int w, int h, int mx, int my, int type, int avg)
{
    if (mx && my) {
        LOCAL_ALIGNED_16(uint8_t, tmp, [64 * (64 + 4)]);
        Taps t = taps(ff_vp9_subpel_filters[type][mx]);
        if (t.neg) hor(tmp, 64, src - ss, ss, w, h + 3, &t, 1, 0);
        else       hor(tmp, 64, src - ss, ss, w, h + 3, &t, 0, 0);
        src = tmp + 64;
        ss = 64;
    } else if (mx) {
        Taps t = taps(ff_vp9_subpel_filters[type][mx]);
        if (t.neg) hor(dst, ds, src, ss, w, h, &t, 1, avg);
        else       hor(dst, ds, src, ss, w, h, &t, 0, avg);
        return;
    }
    {
        Taps t = taps(ff_vp9_subpel_filters[type][my]);
        if (t.neg) ver(dst, ds, src, ss, w, h, &t, 1, avg);
        else       ver(dst, ds, src, ss, w, h, &t, 0, avg);
    }
}

#define FN(op, avg, w, type)                                                     \
static void op##w##_##type(uint8_t *dst, ptrdiff_t ds, const uint8_t *src,       \
                           ptrdiff_t ss, int h, int mx, int my)                  \
{                                                                                \
    mc(dst, ds, src, ss, w, h, mx, my, FILTER_8TAP_##type, avg);                 \
}
#define FNS(w)                                                                   \
    FN(put, 0, w, SMOOTH) FN(put, 0, w, REGULAR) FN(put, 0, w, SHARP)            \
    FN(avg, 1, w, SMOOTH) FN(avg, 1, w, REGULAR) FN(avg, 1, w, SHARP)
FNS(64) FNS(32) FNS(16) FNS(8) FNS(4)

av_cold void ff_vp9dsp_init_mc4_neon(VP9DSPContext *dsp)
{
    int i;
#define SET(idx, w, type)                                                        \
    for (i = 1; i < 4; i++) {                                                    \
        dsp->mc[idx][FILTER_8TAP_##type][0][i & 1][i >> 1] = put##w##_##type;    \
        dsp->mc[idx][FILTER_8TAP_##type][1][i & 1][i >> 1] = avg##w##_##type;    \
    }
#define SETS(idx, w) SET(idx, w, SMOOTH) SET(idx, w, REGULAR) SET(idx, w, SHARP)
    SETS(0, 64) SETS(1, 32) SETS(2, 16) SETS(3, 8) SETS(4, 4)
}
