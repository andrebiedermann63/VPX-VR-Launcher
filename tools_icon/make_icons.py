"""Icon concepts: chrome pinball with X  +  Menger sponge / Sierpinski carpet.
Each concept is drawn per target size with a detail level that suits the size."""
import math, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

SS = 4  # supersampling

BLUE   = (64, 84, 196)
VIOLET = (104, 84, 186)
GOLD   = (226, 186, 84)
GOLD_D = (160, 124, 46)
NAVY   = (14, 17, 44)
DARK   = (22, 22, 28)


def chrome_ball(size, cx, cy, r, with_x=True, x_width=0.16):
    """RGBA layer with a chrome ball (own rendition) and an engraved X."""
    yy, xx = np.mgrid[0:size, 0:size].astype(float)
    dx, dy = (xx - cx) / r, (yy - cy) / r
    d2 = dx * dx + dy * dy
    inside = d2 <= 1.0
    nz = np.sqrt(np.clip(1 - d2, 0, 1))
    # environment: bright sky above a horizon, darker floor below, horizon bends with the sphere
    horizon = 0.08 + 0.25 * dx * dx
    sky = np.clip(0.80 - 0.35 * (dy + 1) / 2, 0, 1)
    floor = np.clip(0.30 + 0.25 * (1 - nz), 0, 1)
    v = np.where(dy < horizon, sky, floor)
    v = v * (0.55 + 0.45 * nz) + (1 - nz) ** 3 * 0.15          # darker rim
    # highlight top-left
    hl = np.exp(-(((dx + 0.38) ** 2 + (dy + 0.42) ** 2) / 0.05))
    v = np.clip(v + hl * 0.6, 0, 1)
    rgb = np.stack([v * 225 + 18, v * 228 + 18, v * 238 + 22], -1)
    alpha = np.clip((1.0 - np.sqrt(d2)) * r / 1.2 + 0.5, 0, 1)   # soft edge
    if with_x:
        # two bars along the diagonals, slightly shortened, rounded look via distance
        u = (dx + dy) / math.sqrt(2)
        w = (dx - dy) / math.sqrt(2)
        bar = np.minimum(np.maximum(np.abs(u) - x_width / 2, np.abs(w) - 0.62),
                         np.maximum(np.abs(w) - x_width / 2, np.abs(u) - 0.62))
        xm = np.clip(-bar * r / 1.2 + 0.5, 0, 1) * inside
        edge = np.clip(1 - np.abs(bar + 0.03) * r / 2.0, 0, 1) * (dy - dx < 0) * 0.35
        xcol = np.array([28, 30, 36]) + 0 * rgb
        rgb = rgb * (1 - xm[..., None]) + xcol * xm[..., None]
        rgb = np.clip(rgb + edge[..., None] * 120 * (1 - xm[..., None]), 0, 255)
    img = np.dstack([np.clip(rgb, 0, 255), alpha * 255]).astype(np.uint8)
    return Image.fromarray(img, "RGBA")


def carpet_squares(x0, y0, s, level):
    """filled squares of a Sierpinski carpet (the solid parts)"""
    if level == 0:
        return [(x0, y0, s)]
    out, t = [], s / 3
    for i in range(3):
        for j in range(3):
            if i == 1 and j == 1:
                continue
            out += carpet_squares(x0 + i * t, y0 + j * t, t, level - 1)
    return out


def rounded_tile(size, color, radius_frac=0.18):
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=int(size * radius_frac), fill=color + (255,))
    return im


# ---------------------------------------------------------------------------
def concept_a(px):
    """Chrome sponge ball: the ball with a carpet engraved instead of plain metal, X on top"""
    S = px * SS
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    r = S * 0.47
    ball = chrome_ball(S, S / 2, S / 2, r, with_x=False)
    im.alpha_composite(ball)
    # engraved carpet behind the X: dark squares holes of level 1/2 inside an inscribed square
    level = 2 if px >= 64 else 1
    side = r * 1.25
    x0 = S / 2 - side / 2
    ov = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    # draw holes: the centre holes of each level
    def holes(x, y, s, lv):
        t = s / 3
        d.rectangle([x + t, y + t, x + 2 * t, y + 2 * t], fill=(40, 52, 150, 215))
        if lv > 1:
            for i in range(3):
                for j in range(3):
                    if not (i == 1 and j == 1):
                        holes(x + i * t, y + j * t, t, lv - 1)
    holes(x0, x0, side, level)
    mask = ball.split()[3]
    ov.putalpha(Image.fromarray(np.minimum(np.array(ov.split()[3]), np.array(mask))))
    im.alpha_composite(ov)
    if px >= 32:
        im.alpha_composite(chrome_x_only(S, r, 0.15))
    return im.resize((px, px), Image.LANCZOS)


def chrome_x_only(S, r, width):
    ball = chrome_ball(S, S / 2, S / 2, r, with_x=True, x_width=width)
    plain = chrome_ball(S, S / 2, S / 2, r, with_x=False)
    a = np.array(ball).astype(int)
    b = np.array(plain).astype(int)
    diff = (np.abs(a[..., :3] - b[..., :3]).sum(-1) > 6)
    out = np.array(ball)
    out[..., 3] = np.where(diff, out[..., 3], 0)
    return Image.fromarray(out, "RGBA")


def concept_b(px):
    """Ball in the carpet: blue/violet carpet tile, chrome ball in the central hole"""
    S = px * SS
    im = rounded_tile(S, NAVY, 0.2)
    m = S * (0.08 if px >= 32 else 0.04)
    side = S - 2 * m
    level = 2 if px >= 128 else 1
    d = ImageDraw.Draw(im)
    gap = max(SS * 0.6, side * 0.012) if px >= 32 else 0
    for k, (x, y, s) in enumerate(carpet_squares(m, m, side, level)):
        # colour by position: top-left blue, bottom-right violet, gold accents on the corners
        fx, fy = (x - m) / side, (y - m) / side
        col = tuple(int(BLUE[i] * (1 - (fx + fy) / 2) + VIOLET[i] * ((fx + fy) / 2)) for i in range(3))
        d.rectangle([x + gap, y + gap, x + s - gap, y + s - gap], fill=col + (255,))
    # gold frame around the central hole
    t = side / 3
    fw = max(SS, side * 0.02)
    d.rectangle([m + t - fw, m + t - fw, m + 2 * t + fw, m + 2 * t + fw], outline=GOLD + (255,), width=int(fw))
    d.rectangle([m + t, m + t, m + 2 * t, m + 2 * t], fill=(8, 9, 24, 255))
    # chrome ball in the hole
    r = t * 0.46
    im.alpha_composite(chrome_ball(S, S / 2, S / 2, r, with_x=px >= 48, x_width=0.22))
    # clip to the rounded tile
    tile = rounded_tile(S, (0, 0, 0), 0.2).split()[3]
    im.putalpha(Image.fromarray(np.minimum(np.array(im.split()[3]), np.array(tile))))
    return im.resize((px, px), Image.LANCZOS)


def iso_cube_faces(cx, cy, a):
    """isometric cube: returns top, left, right face polygons; a = edge length in pixels"""
    c30, s30 = math.cos(math.radians(30)) * a, math.sin(math.radians(30)) * a
    top = [(cx, cy - a), (cx + c30, cy - a + s30), (cx, cy - a + 2 * s30), (cx - c30, cy - a + s30)]
    left = [(cx - c30, cy - a + s30), (cx, cy - a + 2 * s30), (cx, cy + 2 * s30 - a + a), (cx - c30, cy + s30)]
    right = [(cx, cy - a + 2 * s30), (cx + c30, cy - a + s30), (cx + c30, cy + s30), (cx, cy + 2 * s30)]
    return top, left, right, (c30, s30)


def face_point(face, u, v):
    """bilinear point on a parallelogram face: face[0] origin, u along 0->1, v along 0->3"""
    (x0, y0), (x1, y1), _, (x3, y3) = face
    return (x0 + (x1 - x0) * u + (x3 - x0) * v, y0 + (y1 - y0) * u + (y3 - y0) * v)


def concept_c(px):
    """Sponge cube with the chrome ball rolling in front"""
    S = px * SS
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    a = S * 0.40
    cx, cy = S * 0.46, S * 0.50
    top, left, right, _ = iso_cube_faces(cx, cy, a)
    level = 2 if px >= 128 else (1 if px >= 24 else 0)
    for face, col in ((top, GOLD), (left, BLUE), (right, VIOLET)):
        d.polygon(face, fill=col + (255,))
        if level:
            # holes: centre squares of the carpet on each face
            def holes(u0, v0, s, lv):
                t = s / 3
                q = [face_point(face, u0 + t, v0 + t), face_point(face, u0 + 2 * t, v0 + t),
                     face_point(face, u0 + 2 * t, v0 + 2 * t), face_point(face, u0 + t, v0 + 2 * t)]
                d.polygon(q, fill=(10, 11, 30, 255))
                if lv > 1:
                    for i in range(3):
                        for j in range(3):
                            if not (i == 1 and j == 1):
                                holes(u0 + i * t, v0 + j * t, t, lv - 1)
            holes(0, 0, 1, level)
        d.line(face + [face[0]], fill=(12, 12, 30, 255), width=max(1, int(S * 0.008)))
    r = S * 0.21
    ball = chrome_ball(S, S * 0.72, S * 0.74, r, with_x=px >= 32, x_width=0.22)
    # small shadow
    sh = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(sh).ellipse([S * 0.72 - r * 0.9, S * 0.74 + r * 0.75, S * 0.72 + r * 0.9, S * 0.74 + r * 1.05], fill=(0, 0, 0, 110))
    im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(S * 0.01)))
    im.alpha_composite(ball)
    return im.resize((px, px), Image.LANCZOS)


def concept_d(px):
    """VPX ball as the main motif, small sponge cube as a badge (bottom right)"""
    S = px * SS
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    r = S * 0.40
    im.alpha_composite(chrome_ball(S, S * 0.42, S * 0.42, r, with_x=True, x_width=0.2))
    # badge: small iso cube with a dark outline ring for separation
    cube = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(cube)
    a = S * 0.24
    cx, cy = S * 0.74, S * 0.70
    top, left, right, _ = iso_cube_faces(cx, cy, a)
    level = 1 if px >= 24 else 0
    out = max(SS * 2, S * 0.03)
    for face in (top, left, right):
        d.polygon(face, fill=(16, 16, 26, 255))
    cube = cube.filter(ImageFilter.MaxFilter(int(out) // 2 * 2 + 1))
    d = ImageDraw.Draw(cube)
    for face, col in ((top, GOLD), (left, BLUE), (right, VIOLET)):
        d.polygon(face, fill=col + (255,))
        if level:
            q = [face_point(face, 1/3, 1/3), face_point(face, 2/3, 1/3), face_point(face, 2/3, 2/3), face_point(face, 1/3, 2/3)]
            d.polygon(q, fill=(10, 11, 30, 255))
            if px >= 64:
                for i in range(3):
                    for j in range(3):
                        if i == 1 and j == 1:
                            continue
                        u0, v0 = i / 3, j / 3
                        q = [face_point(face, u0 + 1/9, v0 + 1/9), face_point(face, u0 + 2/9, v0 + 1/9),
                             face_point(face, u0 + 2/9, v0 + 2/9), face_point(face, u0 + 1/9, v0 + 2/9)]
                        d.polygon(q, fill=(10, 11, 30, 255))
    im.alpha_composite(cube)
    return im.resize((px, px), Image.LANCZOS)


CONCEPTS = [("A  Chrome sponge ball", concept_a), ("B  Ball in the carpet", concept_b),
            ("C  Sponge cube + ball", concept_c), ("D  VPX ball + sponge badge", concept_d)]
SIZES = [256, 64, 48, 32, 24, 16]

if __name__ == "__main__":
    from PIL import ImageFont
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22)
        small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 13)
    except Exception:
        font = small = ImageFont.load_default()
    row_h = 330
    W = 40 + 256 + 40 + 2 * (64 + 48 + 32 + 24 + 16 + 5 * 18 + 40) + 40
    sheet = Image.new("RGB", (W, 60 + row_h * len(CONCEPTS)), (238, 238, 240))
    d = ImageDraw.Draw(sheet)
    for ci, (name, fn) in enumerate(CONCEPTS):
        y = 30 + ci * row_h
        d.text((40, y), name, fill=(20, 20, 30), font=font)
        icons = {s: fn(s) for s in SIZES}
        icons[256].save(f"/home/claude/icons/concept_{name[0]}_256.png")
        # big on dark tile
        bg = Image.new("RGBA", (296, 276), (32, 32, 38, 255))
        bg.alpha_composite(icons[256], (20, 10))
        sheet.paste(bg.convert("RGB"), (20, y + 36))
        # small sizes on dark and light strips (like taskbar / explorer)
        for bi, bgc in enumerate([(32, 32, 38), (250, 250, 250)]):
            x = 360 + bi * (64 + 48 + 32 + 24 + 16 + 5 * 18 + 40)
            strip = Image.new("RGBA", (64 + 48 + 32 + 24 + 16 + 5 * 18 + 20, 120), bgc + (255,))
            sx = 12
            for s in SIZES[1:]:
                strip.alpha_composite(icons[s], (sx, 50 - s // 2 + 10))
                sx += s + 18
            sheet.paste(strip.convert("RGB"), (x, y + 36))
            # 2x zoom of 32 and 16 (pixel view)
            z = Image.new("RGBA", (32 * 3 + 16 * 3 + 30, 110), bgc + (255,))
            z.alpha_composite(icons[32].resize((96, 96), Image.NEAREST), (6, 6))
            z.alpha_composite(icons[16].resize((48, 48), Image.NEAREST), (6 + 96 + 14, 30))
            sheet.paste(z.convert("RGB"), (x, y + 170))
            d.text((x, y + 284), "64 48 32 24 16 px  |  32 & 16 zoomed", fill=(90, 90, 100), font=small)
    sheet.save("/home/claude/icons/icon_concepts.png")
    print("ok")
