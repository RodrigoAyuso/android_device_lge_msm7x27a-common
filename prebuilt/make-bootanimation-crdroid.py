#!/usr/bin/env python3
"""Make prebuilt/bootanimation-crdroid-240x320.zip from the animation of crDroid.

The original is 1800 pixels wide. On a screen of 240 only its middle would be seen, and
each frame takes 2.7 MB. Keep the middle, where the logo is, and scale it to the screen.
Needs Pillow. Run it from the top of the Android source tree.
"""
import io
import zipfile

from PIL import Image

SOURCE = 'vendor/addons/prebuilt/bootanimation/bootanimation.zip'
TARGET = 'device/lge/msm7x27a-common/prebuilt/bootanimation-crdroid-240x320.zip'
WIDTH = 240
CROP = 960

src = zipfile.ZipFile(SOURCE)
lines = src.read('desc.txt').decode().split('\n')
fps = int(lines[0].split()[2])
frames = []
for name in sorted(n for n in src.namelist() if n.endswith('.png')):
    image = Image.open(io.BytesIO(src.read(name))).convert('RGB')
    left = (image.width - CROP) // 2
    size = (WIDTH, image.height * WIDTH // CROP)
    image = image.crop((left, 0, left + CROP, image.height)).resize(size, Image.LANCZOS)
    data = io.BytesIO()
    image.quantize(32).save(data, 'PNG', optimize=True)
    frames.append((name, data.getvalue()))
lines[0] = '%d %d %d' % (size + (fps,))

with zipfile.ZipFile(TARGET, 'w', zipfile.ZIP_STORED) as out:
    for name, data in [('desc.txt', '\n'.join(lines).encode())] + frames:
        out.writestr(zipfile.ZipInfo(name, (2008, 1, 1, 0, 0, 0)), data)
