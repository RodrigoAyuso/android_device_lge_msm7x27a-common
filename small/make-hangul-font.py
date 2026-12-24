#!/usr/bin/env python3
"""Make small/NotoSansCJK-Regular.ttc, the Korean letters of the Noto font of the tree.

DroidSansFallback.ttf has the Chinese and Japanese characters but no Hangul. fonts.xml
asks for faces 0 to 3 of this file, so all four point to the same font.
Needs fontTools. Run it from the top of the Android source tree.
"""
import io
import struct

from fontTools import subset
from fontTools.ttLib import TTFont

SOURCE = 'external/noto-fonts/cjk/NotoSansCJK-Regular.ttc'
TARGET = 'device/lge/msm7x27a-common/small/NotoSansCJK-Regular.ttc'
KOREAN = 1
FACES = 4

options = subset.Options()
options.layout_features = []
options.hinting = False
options.notdef_outline = True
options.name_IDs = [0, 1, 2, 3, 4, 5, 6, 13, 14]
options.name_languages = [0x409]
options.drop_tables += ['VORG', 'vhea', 'vmtx', 'BASE', 'GPOS', 'GSUB', 'GDEF']

font = TTFont(SOURCE, fontNumber=KOREAN)
subsetter = subset.Subsetter(options)
subsetter.populate(unicodes=[0x20, *range(0x3131, 0x318F), *range(0xAC00, 0xD7A4)])
subsetter.subset(font)
out = io.BytesIO()
font.save(out)
data = bytearray(out.getvalue())

# Offsets count from the start of the file, so move them by the size of the new header.
header = b'ttcf' + struct.pack('>II', 0x00010000, FACES)
shift = len(header) + 4 * FACES
for i in range(struct.unpack('>H', data[4:6])[0]):
    pos = 12 + 16 * i + 8
    offset, = struct.unpack('>I', data[pos:pos + 4])
    data[pos:pos + 4] = struct.pack('>I', offset + shift)

with open(TARGET, 'wb') as target:
    target.write(header + struct.pack('>%dI' % FACES, *[shift] * FACES) + data)
