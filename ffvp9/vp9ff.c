/* Small C interface to the VP9 decoder of FFmpeg, for SoftVPX. */
#include <string.h>
#if defined(__ARM_NEON__) || defined(__ARM_NEON)
#include <arm_neon.h>
#endif
#include "libavcodec/avcodec.h"
#include "libavcodec/vp9dec.h"
#include "vp9ff.h"

struct Vp9Decoder {
    AVCodecContext *avctx;
    AVPacket *pkt;
    AVFrame *frame;
};

Vp9Decoder *vp9ff_open(int fast)
{
    Vp9Decoder *d = av_mallocz(sizeof(*d));
    const AVCodec *codec = avcodec_find_decoder(AV_CODEC_ID_VP9);

    if (!d)
        return NULL;
    av_log_set_level(AV_LOG_QUIET);
    d->pkt = av_packet_alloc();
    d->frame = av_frame_alloc();
    d->avctx = codec ? avcodec_alloc_context3(codec) : NULL;
    if (!d->pkt || !d->frame || !d->avctx) {
        vp9ff_close(d);
        return NULL;
    }
    d->avctx->thread_count = 1;
    if (avcodec_open2(d->avctx, codec, NULL) < 0) {
        vp9ff_close(d);
        return NULL;
    }
    ((VP9Context *)d->avctx->priv_data)->fast = fast;
    return d;
}

void vp9ff_close(Vp9Decoder *d)
{
    if (!d)
        return;
    avcodec_free_context(&d->avctx);
    av_frame_free(&d->frame);
    av_packet_free(&d->pkt);
    av_free(d);
}

int vp9ff_decode(Vp9Decoder *d, const uint8_t *data, size_t size, int64_t pts)
{
    int err;

    if (size > INT_MAX - AV_INPUT_BUFFER_PADDING_SIZE)
        return AVERROR(EINVAL);
    /* a copy, because the decoder reads a little past the end */
    if ((err = av_new_packet(d->pkt, size)) < 0)
        return err;
    memcpy(d->pkt->data, data, size);
    d->pkt->pts = pts;
    err = avcodec_send_packet(d->avctx, d->pkt);
    if (err == AVERROR(EAGAIN)) { /* pictures that nobody asked for */
        while (avcodec_receive_frame(d->avctx, d->frame) >= 0)
            ;
        err = avcodec_send_packet(d->avctx, d->pkt);
    }
    av_packet_unref(d->pkt);
    return err;
}

int vp9ff_get(Vp9Decoder *d, Vp9Picture *p)
{
    int i;

    av_frame_unref(d->frame);
    if (avcodec_receive_frame(d->avctx, d->frame) < 0)
        return 0;
    if (d->frame->format != AV_PIX_FMT_YUV420P)
        return 0;
    for (i = 0; i < 3; i++) {
        p->plane[i] = d->frame->data[i];
        p->stride[i] = d->frame->linesize[i];
    }
    p->width = d->frame->width;
    p->height = d->frame->height;
    p->pts = d->frame->pts;
    return 1;
}

void vp9ff_half(uint8_t *dst, size_t dstStride, const uint8_t *src, size_t srcStride,
                int width, int height)
{
    while (height-- > 0) {
        const uint8_t *a = src, *b = src + srcStride;
        int x = 0;
#if defined(__ARM_NEON__) || defined(__ARM_NEON)
        for (; x + 16 <= width; x += 16) {
            uint8x16x2_t u, v;
            uint16x8_t l, h;
            u.val[0] = vld1q_u8(a + 2 * x); u.val[1] = vld1q_u8(a + 2 * x + 16);
            v.val[0] = vld1q_u8(b + 2 * x); v.val[1] = vld1q_u8(b + 2 * x + 16);
            __builtin_prefetch(a + 2 * x + 128);
            __builtin_prefetch(b + 2 * x + 128);
            l = vpadalq_u8(vpaddlq_u8(u.val[0]), v.val[0]);
            h = vpadalq_u8(vpaddlq_u8(u.val[1]), v.val[1]);
            vst1q_u8(dst + x, vcombine_u8(vrshrn_n_u16(l, 2), vrshrn_n_u16(h, 2)));
        }
#endif
        for (; x < width; x++)
            dst[x] = (a[2 * x] + a[2 * x + 1] + b[2 * x] + b[2 * x + 1] + 2) >> 2;
        src += 2 * srcStride;
        dst += dstStride;
    }
}
