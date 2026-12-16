# Generator aset placeholder (gambar). Ganti PNG di assets/img dengan aset Kenney/itch.io/Pixabay bila mau.
import math, random, os
from PIL import Image, ImageDraw, ImageFont
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "img")
os.makedirs(OUT, exist_ok=True)
K = 2
OL = (70, 45, 35, 255)
def new(): return Image.new("RGBA", (512*K, 512*K), (0, 0, 0, 0))
def E(d, cx, cy, rx, ry, fill, outline=OL, w=6):
    d.ellipse([(cx-rx)*K, (cy-ry)*K, (cx+rx)*K, (cy+ry)*K], fill=fill, outline=outline, width=(w*K if outline else 0))
def P(d, pts, fill, outline=OL, w=6):
    d.polygon([(x*K, y*K) for x, y in pts], fill=fill)
    if outline: d.line([(x*K, y*K) for x, y in pts+[pts[0]]], fill=outline, width=w*K, joint="curve")
def R(d, x0, y0, x1, y1, r, fill, outline=OL, w=6):
    d.rounded_rectangle([x0*K, y0*K, x1*K, y1*K], radius=r*K, fill=fill, outline=outline, width=(w*K if outline else 0))
def L(d, pts, w=6, fill=OL): d.line([(x*K, y*K) for x, y in pts], fill=fill, width=w*K)
def save(im, name, size=256): im.resize((size, size), Image.LANCZOS).save(os.path.join(OUT, name + ".png"))
def eyes(d, cx, y, dx, r=24):
    for s in (-1, 1):
        E(d, cx+s*dx, y, r, r*1.1, (255, 255, 255, 255), OL, 5)
        E(d, cx+s*dx, y+4, r*0.55, r*0.65, (30, 30, 40, 255), None)
        E(d, cx+s*dx+5, y-2, r*0.2, r*0.2, (255, 255, 255, 255), None)
def star_pts(cx, cy, Ro, ri):
    pts = []
    for i in range(10):
        a = -math.pi/2 + i*math.pi/5
        r = Ro if i % 2 == 0 else ri
        pts.append((cx+r*math.cos(a), cy+r*math.sin(a)))
    return pts

PINK = (255, 150, 170, 255)
# ---------- HEWAN ----------
im = new(); d = ImageDraw.Draw(im)
P(d, [(95, 215), (115, 55), (225, 135)], (250, 170, 70, 255)); P(d, [(417, 215), (397, 55), (287, 135)], (250, 170, 70, 255))
P(d, [(125, 190), (130, 100), (190, 140)], PINK, None); P(d, [(387, 190), (382, 100), (322, 140)], PINK, None)
E(d, 256, 295, 190, 165, (250, 170, 70, 255)); eyes(d, 256, 275, 72)
P(d, [(238, 322), (274, 322), (256, 344)], PINK, OL, 4); L(d, [(256, 344), (256, 362)], 5)
d.arc([206*K, 345*K, 256*K, 385*K], 0, 160, fill=OL, width=5*K); d.arc([256*K, 345*K, 306*K, 385*K], 20, 180, fill=OL, width=5*K)
for s in (-1, 1):
    L(d, [(256+s*60, 335), (256+s*140, 315)], 4); L(d, [(256+s*60, 350), (256+s*140, 355)], 4)
save(im, "cat")
im = new(); d = ImageDraw.Draw(im)
E(d, 85, 270, 55, 115, (130, 80, 40, 255)); E(d, 427, 270, 55, 115, (130, 80, 40, 255))
E(d, 256, 290, 170, 160, (210, 155, 95, 255)); E(d, 256, 345, 90, 68, (248, 228, 195, 255), OL, 5)
eyes(d, 256, 255, 68); E(d, 256, 312, 34, 22, (35, 30, 35, 255), None)
L(d, [(256, 332), (256, 365)], 5); d.arc([216*K, 345*K, 256*K, 385*K], 0, 180, fill=OL, width=5*K); d.arc([256*K, 345*K, 296*K, 385*K], 0, 180, fill=OL, width=5*K)
E(d, 256, 398, 24, 30, PINK, OL, 4)
save(im, "dog")
im = new(); d = ImageDraw.Draw(im)
E(d, 125, 130, 26, 45, (245, 225, 170, 255)); E(d, 387, 130, 26, 45, (245, 225, 170, 255))
E(d, 58, 215, 55, 30, (250, 250, 250, 255)); E(d, 454, 215, 55, 30, (250, 250, 250, 255))
E(d, 256, 270, 172, 172, (252, 252, 252, 255)); E(d, 175, 170, 66, 52, (45, 45, 55, 255), None); E(d, 400, 300, 46, 60, (45, 45, 55, 255), None)
E(d, 256, 372, 112, 76, PINK, OL, 5); E(d, 215, 375, 14, 22, (190, 95, 110, 255), None); E(d, 297, 375, 14, 22, (190, 95, 110, 255), None)
eyes(d, 256, 245, 72)
save(im, "cow")
im = new(); d = ImageDraw.Draw(im)
E(d, 256, 270, 232, 232, (205, 120, 40, 255))
E(d, 105, 105, 42, 42, (235, 175, 60, 255)); E(d, 407, 105, 42, 42, (235, 175, 60, 255))
E(d, 256, 285, 160, 152, (250, 205, 95, 255)); E(d, 256, 345, 78, 56, (255, 238, 195, 255), OL, 5)
eyes(d, 256, 260, 66); P(d, [(232, 312), (280, 312), (256, 340)], (110, 60, 40, 255), OL, 4)
L(d, [(256, 340), (256, 365)], 5); d.arc([214*K, 350*K, 256*K, 392*K], 0, 170, fill=OL, width=5*K); d.arc([256*K, 350*K, 298*K, 392*K], 10, 180, fill=OL, width=5*K)
save(im, "lion")
im = new(); d = ImageDraw.Draw(im)
E(d, 185, 125, 48, 125, (255, 255, 255, 255)); E(d, 327, 125, 48, 125, (255, 255, 255, 255))
E(d, 185, 135, 24, 95, PINK, None); E(d, 327, 135, 24, 95, PINK, None)
E(d, 256, 330, 165, 145, (255, 255, 255, 255)); eyes(d, 256, 310, 64)
E(d, 256, 352, 18, 13, PINK, OL, 4); L(d, [(256, 365), (256, 378)], 4)
R(d, 238, 375, 274, 418, 8, (255, 255, 255, 255), OL, 4); L(d, [(256, 378), (256, 418)], 3)
E(d, 160, 355, 26, 16, (255, 200, 210, 255), None); E(d, 352, 355, 26, 16, (255, 200, 210, 255), None)
save(im, "rabbit")
im = new(); d = ImageDraw.Draw(im)
G = (160, 172, 205, 255)
E(d, 75, 270, 85, 115, G); E(d, 437, 270, 85, 115, G); E(d, 85, 270, 48, 78, (225, 175, 195, 255), None); E(d, 427, 270, 48, 78, (225, 175, 195, 255), None)
R(d, 222, 300, 290, 470, 34, G); E(d, 256, 265, 155, 150, G)
R(d, 226, 340, 286, 470, 30, G, None); L(d, [(226, 400), (286, 400)], 3, (110, 120, 155, 255)); L(d, [(226, 430), (286, 430)], 3, (110, 120, 155, 255))
eyes(d, 256, 225, 70, 20)
save(im, "elephant")
# ---------- BENDA ----------
im = new(); d = ImageDraw.Draw(im)
R(d, 245, 95, 268, 190, 8, (120, 75, 40, 255)); E(d, 330, 135, 62, 26, (90, 190, 80, 255), OL, 5)
E(d, 256, 305, 175, 165, (232, 45, 55, 255)); E(d, 185, 245, 28, 48, (255, 150, 150, 255), None)
save(im, "apple")
im = new(); d = ImageDraw.Draw(im)
cols = [(235, 60, 60), (250, 200, 40), (60, 130, 230), (90, 190, 90), (255, 140, 40), (150, 90, 220)]
box = [56*K, 56*K, 456*K, 456*K]
for i, c in enumerate(cols): d.pieslice(box, i*60, (i+1)*60, fill=c+(255,))
E(d, 256, 256, 200, 200, None, OL, 8); E(d, 256, 256, 38, 38, (255, 255, 255, 255), OL, 5)
save(im, "ball")
im = new(); d = ImageDraw.Draw(im)
P(d, [(380, 256), (490, 160), (490, 352)], (255, 170, 60, 255)); P(d, [(190, 160), (260, 90), (300, 170)], (255, 170, 60, 255))
E(d, 235, 256, 175, 112, (255, 140, 40, 255)); E(d, 330, 256, 20, 100, (255, 190, 100, 255), None)
E(d, 140, 235, 26, 26, (255, 255, 255, 255), OL, 5); E(d, 145, 238, 12, 12, (30, 30, 40, 255), None)
d.arc([75*K, 255*K, 135*K, 305*K], 10, 100, fill=OL, width=5*K)
save(im, "fish")
# ---------- BENTUK & WARNA ----------
im = new(); d = ImageDraw.Draw(im); E(d, 256, 256, 205, 205, (255, 120, 50, 255), OL, 8); save(im, "circle")
im = new(); d = ImageDraw.Draw(im); R(d, 62, 62, 450, 450, 36, (60, 130, 230, 255), OL, 8); save(im, "square")
im = new(); d = ImageDraw.Draw(im); P(d, [(256, 55), (465, 445), (47, 445)], (250, 200, 40, 255), OL, 8); save(im, "triangle")
im = new(); d = ImageDraw.Draw(im); P(d, star_pts(256, 270, 225, 100), (160, 95, 225, 255), OL, 8); save(im, "star")
for n, c in {"red": (235, 50, 55), "blue": (50, 120, 235), "yellow": (250, 210, 40), "green": (70, 185, 85)}.items():
    im = new(); d = ImageDraw.Draw(im); R(d, 50, 50, 462, 462, 80, c+(255,), (255, 255, 255, 255), 14); save(im, n)
im = new(); d = ImageDraw.Draw(im); P(d, star_pts(256, 270, 235, 105), (255, 205, 40, 255), (200, 130, 20, 255), 10); save(im, "star_gold", 128)
im = new(); d = ImageDraw.Draw(im); P(d, star_pts(256, 270, 235, 105), (200, 205, 215, 255), (150, 155, 170, 255), 10); save(im, "star_gray", 128)
# ---------- MASKOT ----------
im = new(); d = ImageDraw.Draw(im)
KH = (200, 165, 90, 255)
R(d, 135, 385, 377, 520, 60, KH); L(d, [(200, 390), (200, 512)], 12, (120, 80, 45, 255)); L(d, [(312, 390), (312, 512)], 12, (120, 80, 45, 255))
E(d, 140, 255, 38, 70, (110, 70, 40, 255)); E(d, 372, 255, 38, 70, (110, 70, 40, 255))
E(d, 256, 255, 130, 125, (255, 216, 175, 255))
E(d, 256, 135, 108, 88, KH); R(d, 150, 135, 362, 165, 6, (140, 95, 50, 255), OL, 4); E(d, 256, 168, 185, 36, (185, 150, 75, 255))
for s in (-1, 1):
    E(d, 256+s*52, 262, 17, 20, (35, 30, 40, 255), None); E(d, 256+s*52+6, 255, 6, 6, (255, 255, 255, 255), None)
    E(d, 256+s*88, 305, 24, 15, (255, 160, 170, 255), None)
d.arc([205*K, 270*K, 307*K, 345*K], 20, 160, fill=OL, width=7*K)
save(im, "mascot", 400); im.resize((128, 128), Image.LANCZOS).save(os.path.join(OUT, "..", "..", "icon.png"))
# ---------- IKON DUNIA ----------
def fnt(sz):
    try: return ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", sz)
    except Exception: return ImageFont.load_default()
im = Image.new("RGBA", (256, 256), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for i, (ch, c) in enumerate([("A", (235, 60, 60)), ("B", (60, 130, 230)), ("C", (80, 185, 90))]):
    x = 10 + i*80; y = 70 + (i % 2)*30
    d.rounded_rectangle([x, y, x+72, y+100], 16, fill=c+(255,), outline=(255, 255, 255, 255), width=4)
    d.text((x+36, y+50), ch, font=fnt(60), fill=(255, 255, 255, 255), anchor="mm")
im.save(os.path.join(OUT, "abc.png"))
im = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
for n, pos in [("circle", (8, 20)), ("square", (130, 20)), ("triangle", (70, 130))]:
    s = Image.open(os.path.join(OUT, n + ".png")).resize((118, 118), Image.LANCZOS); im.paste(s, pos, s)
im.save(os.path.join(OUT, "shapes_icon.png"))
# ---------- LATAR ----------
random.seed(7)
W, H = 1280, 720
bg = Image.new("RGB", (W, H)); px = bg.load()
for y in range(H):
    t = y/H; c = (int(120+85*t), int(200+40*t), int(245+10*t))
    for x in range(W): px[x, y] = c
d = ImageDraw.Draw(bg, "RGBA")
d.ellipse([1020, 40, 1180, 200], fill=(255, 240, 150, 120)); d.ellipse([1050, 70, 1150, 170], fill=(255, 225, 80, 255))
for cx, cy in [(180, 110), (560, 70), (860, 150)]:
    for dx, dy, r in [(0, 0, 45), (50, 10, 38), (-50, 12, 35), (20, -20, 38)]:
        d.ellipse([cx+dx-r, cy+dy-r*0.7, cx+dx+r, cy+dy+r*0.7], fill=(255, 255, 255, 235))
d.ellipse([-300, 470, 700, 1000], fill=(150, 215, 140, 255)); d.ellipse([500, 500, 1600, 1050], fill=(135, 205, 120, 255))
d.ellipse([-200, 600, 1500, 1100], fill=(105, 185, 95, 255))
for _ in range(60):
    x = random.randint(0, W); y = random.randint(620, 715)
    c = random.choice([(255, 120, 150), (255, 220, 80), (255, 255, 255), (190, 130, 240)])
    d.ellipse([x-6, y-6, x+6, y+6], fill=c+(255,)); d.ellipse([x-2, y-2, x+2, y+2], fill=(255, 200, 60, 255))
bg.save(os.path.join(OUT, "bg.png"))

# ---------- v0.3: hewan baru, rumah, bayangan bentuk ----------
im = new(); d = ImageDraw.Draw(im)
P(d, [(100, 215), (110, 95), (215, 150)], (245, 140, 160, 255)); P(d, [(412, 215), (402, 95), (297, 150)], (245, 140, 160, 255))
E(d, 256, 290, 190, 165, (255, 182, 193, 255)); eyes(d, 256, 255, 72, 22)
E(d, 256, 340, 92, 66, (255, 140, 165, 255)); E(d, 222, 340, 14, 24, (190, 80, 110, 255), None); E(d, 290, 340, 14, 24, (190, 80, 110, 255), None)
E(d, 140, 330, 28, 18, (255, 120, 140, 255), None); E(d, 372, 330, 28, 18, (255, 120, 140, 255), None)
save(im, "pig")
im = new(); d = ImageDraw.Draw(im)
E(d, 256, 100, 20, 36, (255, 225, 70, 255)); E(d, 256, 270, 185, 175, (255, 225, 70, 255)); eyes(d, 256, 235, 80, 22)
E(d, 256, 335, 112, 50, (255, 150, 30, 255)); L(d, [(150, 335), (362, 335)], 5)
E(d, 130, 330, 28, 18, (255, 170, 120, 255), None); E(d, 382, 330, 28, 18, (255, 170, 120, 255), None)
save(im, "duck")
im = new(); d = ImageDraw.Draw(im)
G2 = (110, 200, 90, 255)
E(d, 140, 150, 72, 72, G2); E(d, 372, 150, 72, 72, G2)
E(d, 256, 305, 205, 150, G2)
for cx in (140, 372):
    E(d, cx, 150, 44, 48, (255, 255, 255, 255), OL, 5); E(d, cx, 158, 24, 28, (30, 30, 40, 255), None); E(d, cx+8, 148, 8, 8, (255, 255, 255, 255), None)
d.arc([110*K, 250*K, 402*K, 420*K], 15, 165, fill=OL, width=7*K)
E(d, 232, 285, 6, 8, OL, None); E(d, 280, 285, 6, 8, OL, None)
E(d, 120, 345, 28, 16, (255, 160, 170, 255), None); E(d, 392, 345, 28, 16, (255, 160, 170, 255), None)
save(im, "frog")
im = new(); d = ImageDraw.Draw(im)
R(d, 90, 200, 422, 450, 10, (215, 60, 50, 255)); P(d, [(55, 215), (256, 65), (457, 215)], (150, 40, 35, 255))
R(d, 190, 295, 322, 450, 6, (245, 235, 225, 255)); L(d, [(190, 295), (322, 450)], 6); L(d, [(322, 295), (190, 450)], 6)
R(d, 226, 140, 286, 190, 6, (245, 235, 225, 255)); L(d, [(256, 140), (256, 190)], 4)
save(im, "barn")
im = new(); d = ImageDraw.Draw(im)
R(d, 220, 270, 292, 480, 12, (130, 85, 50, 255))
for cx, cy, rx, ry in [(256, 190, 140, 120), (160, 255, 90, 75), (352, 255, 90, 75)]: E(d, cx, cy, rx, ry, (70, 170, 70, 255))
save(im, "tree")
for n in ("circle", "square", "triangle", "star"):
    s = Image.open(os.path.join(OUT, n + ".png")).convert("RGBA"); a = s.split()[3]
    hole = Image.new("RGBA", s.size, (150, 162, 190, 255)); hole.putalpha(a.point(lambda v: int(v*0.85)))
    hole.save(os.path.join(OUT, n + "_hole.png"))
print("gambar selesai")
