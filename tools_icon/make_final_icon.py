"""Final icon: concept C (sponge cube + chrome ball), tight margin, one render per size -> .ico"""
import struct, io
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import make_icons as mk

SIZES = [16, 20, 24, 32, 40, 48, 64, 128, 256]

def render(px):
    # render big with the detail level of this size, crop to content, fit with a narrow margin
    big = mk.concept_c(px * 4) if px <= 64 else mk.concept_c(px * 2)
    # concept_c picks detail from its px argument -> render with the real size's detail instead
    big = render_detail(px)
    a = np.array(big)[..., 3]
    ys, xs = np.nonzero(a > 8)
    box = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    content = big.crop(box)
    margin = round(px * 0.03)
    inner = px - 2 * margin
    w, h = content.size
    s = inner / max(w, h)
    nw, nh = max(1, round(w * s)), max(1, round(h * s))
    content = content.resize((nw, nh), Image.LANCZOS)
    out = Image.new("RGBA", (px, px), (0, 0, 0, 0))
    out.alpha_composite(content, ((px - nw) // 2, (px - nh) // 2))
    return out

def render_detail(px):
    # same drawing as concept_c, but at a large working size while keeping the detail level of px
    orig = mk.SS
    mk.SS = max(4, 1024 // px)
    try:
        img = mk.concept_c.__wrapped__(px) if hasattr(mk.concept_c, "__wrapped__") else concept_c_noresize(px)
    finally:
        mk.SS = orig
    return img

def concept_c_noresize(px):
    # concept_c resizes at the end; undo that by temporarily replacing Image.resize target
    real_resize = Image.Image.resize
    def keep(self, size, *a, **k):
        if size == (px, px):
            return self
        return real_resize(self, size, *a, **k)
    Image.Image.resize = keep
    try:
        return mk.concept_c(px)
    finally:
        Image.Image.resize = real_resize

def dib(img):
    """32-bit BGRA DIB with AND mask, as used in classic ICO entries"""
    w, h = img.size
    arr = np.array(img)
    bgra = arr[::-1, :, [2, 1, 0, 3]].tobytes()
    row = ((w + 31) // 32) * 4
    mask = bytearray()
    for y in range(h - 1, -1, -1):
        bits = 0; line = bytearray(row)
        for x in range(w):
            if arr[y, x, 3] == 0:
                line[x // 8] |= 0x80 >> (x % 8)
        mask += line
    header = struct.pack("<IiiHHIIiiII", 40, w, h * 2, 1, 32, 0, len(bgra) + len(mask), 0, 0, 0, 0)
    return header + bgra + bytes(mask)

imgs = {px: render(px) for px in SIZES}
entries = []
for px in SIZES:
    if px >= 256:
        b = io.BytesIO(); imgs[px].save(b, "PNG"); data = b.getvalue()
    else:
        data = dib(imgs[px])
    entries.append((px, data))
with open("VPX_VR_Launcher.ico", "wb") as f:
    f.write(struct.pack("<HHH", 0, 1, len(entries)))
    off = 6 + 16 * len(entries)
    for px, data in entries:
        f.write(struct.pack("<BBBBHHII", px % 256, px % 256, 0, 0, 1, 32, len(data), off))
        off += len(data)
    for _, data in entries:
        f.write(data)
imgs[256].save("icon_256.png")

# preview sheet
W = 980
sheet = Image.new("RGB", (W, 420), (238, 238, 240))
d = ImageDraw.Draw(sheet)
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 13)
for bi, bg in enumerate([(32, 32, 38), (250, 250, 250)]):
    y0 = 20 + bi * 200
    strip = Image.new("RGBA", (W - 40, 180), bg + (255,))
    strip.alpha_composite(imgs[128], (10, 26))
    x = 160
    for px in [64, 48, 40, 32, 24, 20, 16]:
        strip.alpha_composite(imgs[px], (x, 90 - px // 2))
        x += px + 22
    strip.alpha_composite(imgs[32].resize((128, 128), Image.NEAREST), (x + 20, 26))
    strip.alpha_composite(imgs[16].resize((96, 96), Image.NEAREST), (x + 170, 42))
    sheet.paste(strip.convert("RGB"), (20, y0))
d.text((20, 402), "128 | 64 48 40 32 24 20 16 px | 32 and 16 zoomed", fill=(90, 90, 100), font=font)
sheet.save("icon_final_preview.png")
print("ok", [len(e[1]) for e in entries])
