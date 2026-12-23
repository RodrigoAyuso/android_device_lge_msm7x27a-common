/* Small C interface to the VP9 decoder of FFmpeg, for SoftVPX. */
#ifndef VP9FF_H
#define VP9FF_H
#include <stddef.h>
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif

typedef struct Vp9Decoder Vp9Decoder;
typedef struct Vp9Picture {
    const uint8_t *plane[3];   /* I420, valid until the next call */
    int stride[3];
    int width, height;
    int64_t pts;
} Vp9Picture;

/* fast: 0 is exact. 1 skips the loop filter in shown inter frames, 2 also uses
 * shorter interpolation filters there. Hidden and intra frames stay exact. */
Vp9Decoder *vp9ff_open(int fast);
void vp9ff_close(Vp9Decoder *d);
/* Return 0, or a negative number when the data can not be decoded. */
int vp9ff_decode(Vp9Decoder *d, const uint8_t *data, size_t size, int64_t pts);
/* Returns 1 and fills p when there is another picture. */
int vp9ff_get(Vp9Decoder *d, Vp9Picture *p);

/* Averages each 2x2 square: width and height are those of the result. */
void vp9ff_half(uint8_t *dst, size_t dstStride, const uint8_t *src, size_t srcStride,
                int width, int height);

#ifdef __cplusplus
}
#endif
#endif
