"""Convert a PNG to a 9-bit (RRRGGGBBB) .mif, address = y*width + x.
Usage: python3 png2mif.py image.png out.mif WIDTH HEIGHT"""
import sys
from PIL import Image
src, out, W, H = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
im = Image.open(src).convert('RGB').resize((W, H), Image.NEAREST)
px = im.load()
with open(out, 'w') as f:
    f.write(f"WIDTH=9;\nDEPTH={W*H};\nADDRESS_RADIX=HEX;\nDATA_RADIX=BIN;\nCONTENT BEGIN\n")
    for y in range(H):
        for x in range(W):
            r, g, b = (v >> 5 for v in px[x, y])          # 8-bit -> 3-bit
            f.write(f"{y*W+x:X} : {r:03b}{g:03b}{b:03b};\n")
    f.write("END;\n")
