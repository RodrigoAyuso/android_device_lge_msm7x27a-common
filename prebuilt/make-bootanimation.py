#!/usr/bin/env python3
"""Make prebuilt/bootanimation-240x320.zip from vendor/cm/bootanimation/bootanimation.tar.

30 fps instead of 60, for half of the CPU time while the system starts.
Needs Pillow. Run it from the top of the Android source tree.
"""
import io
import tarfile
import zipfile

from PIL import Image

SOURCE = 'vendor/cm/bootanimation/bootanimation.tar'
TARGET = 'device/lge/msm7x27a-common/prebuilt/bootanimation-240x320.zip'
SIZE = (240, 80)
FPS = 30
# type, count, source part, frames
PARTS = [
    # Starts after a second of black and a stray dot.
    ('p', 1, 0, range(62, 105, 2)),
    # The loop. The rest of the source part is a still picture. It always ends the round,
    # so that the logo goes on from the same picture.
    ('c', 0, 1, range(0, 88, 2)),
    # The logo, at one and a half times the speed because the system is waiting.
    ('c', 1, 2, range(0, 166, 3)),
    ('c', 1, 4, range(1, 19, 2)),
]

tar = tarfile.open(SOURCE)
names = {}
for member in tar.getmembers():
    path = member.name.split('/')
    if member.isfile() and path[-1].endswith('.png'):
        names.setdefault(path[-2], []).append((path[-1], member))

desc = '%d %d %d\n' % (SIZE + (FPS,))
with zipfile.ZipFile(TARGET, 'w', zipfile.ZIP_STORED) as out:
    def add(name, data):
        out.writestr(zipfile.ZipInfo(name, (2008, 1, 1, 0, 0, 0)), data)

    files = []
    for number, (kind, count, source, frames) in enumerate(PARTS):
        desc += '%s %d 0 part%d\n' % (kind, count, number)
        members = [m for _, m in sorted(names['part%d' % source], key=lambda x: x[0])]
        for index, frame in enumerate(frames):
            image = Image.open(tar.extractfile(members[frame])).convert('RGB')
            image = image.resize(SIZE, Image.LANCZOS).quantize(64)
            data = io.BytesIO()
            image.save(data, 'PNG', optimize=True)
            files.append(('part%d/%05d.png' % (number, index), data.getvalue()))
    add('desc.txt', desc)
    for name, data in files:
        add(name, data)
