/*
 * vp9bench file.ivf frames vpx|0|1|2 full|half
 * Decodes with libvpx, or with libffvp9 at the given "fast" level, and copies each
 * picture twice as the media framework does: out of the decoder and to the screen.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <time.h>
#include "vp9ff.h"
#include "vpx/vp8dx.h"
#include "vpx/vpx_decoder.h"

#define MAX_SIZE (1920 * 1088 * 3 / 2)

static double now(void)
{
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return t.tv_sec + t.tv_nsec / 1e9;
}

static double cpu(void)
{
    struct rusage r;
    getrusage(RUSAGE_SELF, &r);
    return r.ru_utime.tv_sec + r.ru_stime.tv_sec + (r.ru_utime.tv_usec + r.ru_stime.tv_usec) / 1e6;
}

static void show(uint8_t *out, uint8_t *screen, const uint8_t *const *plane, const int *stride,
                 int width, int height, int half)
{
    uint8_t *q = out;
    int i, y;

    if (half) {
        width = (width / 2) & ~1;
        height = (height / 2) & ~1;
    }
    for (i = 0; i < 3; i++) {
        int w = i ? (width + 1) / 2 : width, h = i ? (height + 1) / 2 : height;
        if (half)
            vp9ff_half(q, w, plane[i], stride[i], w, h);
        else
            for (y = 0; y < h; y++)
                memcpy(q + y * w, plane[i] + y * stride[i], w);
        q += w * h;
    }
    memcpy(screen, out, q - out);
}

int main(int argc, char **argv)
{
    static uint8_t in[1 << 20];
    uint8_t *out = malloc(MAX_SIZE), *screen = malloc(MAX_SIZE), h[32];
    int max, vpx, half, n = 0, shown = 0, errors = 0;
    vpx_codec_ctx_t ctx;
    Vp9Decoder *d = NULL;
    double t, c;
    FILE *f;

    if (argc < 5 || !(f = fopen(argv[1], "rb")) || fread(h, 1, 32, f) != 32 || !out || !screen) {
        fprintf(stderr, "vp9bench file.ivf frames vpx|0|1|2 full|half\n");
        return 1;
    }
    max = atoi(argv[2]);
    vpx = !strcmp(argv[3], "vpx");
    half = !strcmp(argv[4], "half");
    if (vpx) {
        vpx_codec_dec_cfg_t cfg = { 1, 0, 0 };
        if (vpx_codec_dec_init(&ctx, &vpx_codec_vp9_dx_algo, &cfg, 0))
            return 1;
    } else if (!(d = vp9ff_open(atoi(argv[3])))) {
        return 1;
    }

    t = now();
    c = cpu();
    while (n < max && fread(h, 1, 12, f) == 12) {
        unsigned size = h[0] | h[1] << 8 | h[2] << 16 | (unsigned)h[3] << 24;
        if (size > sizeof(in) || fread(in, 1, size, f) != size)
            break;
        if (vpx) {
            vpx_codec_iter_t it = NULL;
            vpx_image_t *i;
            errors += vpx_codec_decode(&ctx, in, size, NULL, 0) != VPX_CODEC_OK;
            while ((i = vpx_codec_get_frame(&ctx, &it))) {
                const uint8_t *plane[3] = { i->planes[0], i->planes[1], i->planes[2] };
                if (i->d_w * i->d_h * 3 / 2 < MAX_SIZE)
                    show(out, screen, plane, i->stride, i->d_w, i->d_h, half);
                shown++;
            }
        } else {
            Vp9Picture p;
            errors += vp9ff_decode(d, in, size, n) < 0;
            while (vp9ff_get(d, &p)) {
                if (p.width * p.height * 3 / 2 < MAX_SIZE)
                    show(out, screen, p.plane, p.stride, p.width, p.height, half);
                shown++;
            }
        }
        n++;
    }
    c = cpu() - c;
    t = now() - t;
    printf("%d frames, %d shown, %d errors, %.1f ms cpu per frame, %.1f fps\n",
           n, shown, errors, 1000 * c / n, n / t);
    return 0;
}
