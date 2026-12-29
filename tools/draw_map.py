# -*- coding: utf-8 -*-
"""生成《峡谷争锋》6000x6000 地图示意图（与设计书第 5 节坐标严格一致）。"""
import math
from PIL import Image, ImageDraw, ImageFont

W = H = 6000
SCALE = 0.2
PAD = 130
MAP_PX = int(W * SCALE)
CW, CH = MAP_PX + PAD * 2, MAP_PX + PAD * 2 + 170

C_BG = (11, 14, 22)
C_FRAME = (60, 72, 96)
C_TERRAIN = (18, 23, 34)
C_LANE = (44, 53, 74)
C_LANE_EDGE = (72, 88, 120)
C_RIVER = (24, 62, 84)
C_RIVER_EDGE = (48, 122, 150)
C_GRASS = (34, 92, 76)
C_BLUE = (58, 212, 255)
C_RED = (255, 90, 122)
C_NEUTRAL = (200, 162, 74)
C_GOLD = (247, 214, 120)
C_TEXT = (214, 224, 240)
C_DIM = (130, 145, 170)

def p(x, y):
    return (PAD + x * SCALE, PAD + y * SCALE)

def font(size, bold=False):
    path = "C:/Windows/Fonts/msyhbd.ttc" if bold else "C:/Windows/Fonts/msyh.ttc"
    return ImageFont.truetype(path, size)

img = Image.new("RGB", (CW, CH), C_BG)
d = ImageDraw.Draw(img, "RGBA")

d.rectangle([PAD, PAD, PAD + MAP_PX, PAD + MAP_PX], fill=C_TERRAIN, outline=C_FRAME, width=3)

for i in range(0, 6001, 1000):
    x0, y0 = p(i, 0); x1, y1 = p(i, H)
    d.line([x0, y0, x1, y1], fill=(255, 255, 255, 10), width=1)
    x0, y0 = p(0, i); x1, y1 = p(W, i)
    d.line([x0, y0, x1, y1], fill=(255, 255, 255, 10), width=1)

# ---- 兵线 ----
lanes = [
    [(760, 5240), (700, 700), (5240, 760)],   # 上路：左边缘 → 顶边
    [(760, 5240), (5240, 760)],               # 中路：对角
    [(760, 5240), (5300, 5300), (5240, 760)], # 下路：底边 → 右边缘
]
for pts in lanes:
    xy = [p(*q) for q in pts]
    d.line(xy, fill=C_LANE_EDGE, width=int(276 * SCALE), joint="curve")
    d.line(xy, fill=C_LANE, width=int(260 * SCALE), joint="curve")

# ---- 河道（副对角线，宽 320）----
d.line([p(700, 700), p(5300, 5300)], fill=C_RIVER_EDGE, width=int(352 * SCALE))
d.line([p(700, 700), p(5300, 5300)], fill=C_RIVER, width=int(320 * SCALE))

# ---- 基地平台 + 泉水 ----
for (bx, by), col, name, anchor_side in [((760, 5240), C_BLUE, "蓝方", 1), ((5240, 760), C_RED, "红方", -1)]:
    cx, cy = p(bx, by)
    r = 430 * SCALE
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=col + (24,), outline=col + (110,), width=2)
    rr = 300 * SCALE
    d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], fill=col + (46,), outline=col + (180,), width=2)
    d.text((cx, cy + anchor_side * (r + 12)), f"{name}泉水", font=font(14, True), fill=col,
           anchor="mt" if anchor_side > 0 else "mb")

# ---- 水晶（菱形，在基地出口）----
for (cx0, cy0), col in [((1200, 4800), C_BLUE), ((4800, 1200), C_RED)]:
    cx, cy = p(cx0, cy0)
    s = 22
    d.polygon([(cx, cy - s), (cx + s, cy), (cx, cy + s), (cx - s, cy)],
              fill=col, outline=(255, 255, 255, 235))

# ---- 防御塔 ----
towers = {
    "blue": [(700, 3850), (700, 2650), (1550, 4450), (2260, 3740), (2150, 5300), (3350, 5300)],
    "red": [(3850, 700), (2650, 700), (4450, 1550), (3740, 2260), (5300, 2150), (5300, 3350)],
}
for side, pts in towers.items():
    col = C_BLUE if side == "blue" else C_RED
    for tx, ty in pts:
        cx, cy = p(tx, ty)
        s = 56 * SCALE / 2 + 3
        d.rectangle([cx - s, cy - s, cx + s, cy + s], fill=col, outline=(255, 255, 255, 210))
        d.line([cx - s, cy - s, cx + s, cy + s], fill=(255, 255, 255, 150), width=1)

# ---- 草丛 ----
grass = [(2900, 2200), (3100, 3800), (1350, 3450), (4650, 2550), (3250, 4650), (2750, 1350)]
for i, (gx, gy) in enumerate(grass, 1):
    w, h = 220 * SCALE, 160 * SCALE
    cx, cy = p(gx, gy)
    d.rounded_rectangle([cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2], radius=6,
                        fill=C_GRASS + (190,), outline=(120, 210, 160, 200), width=1)
    d.text((cx, cy), f"G{i}", font=font(12, True), fill=(200, 245, 220), anchor="mm")

# ---- 野区营地 ----
camps = [
    (1900, 2600, "蓝BUFF", (-58, 0)), (2600, 4200, "红BUFF", (0, 26)),
    (1150, 1750, "小野", (0, -22)), (1600, 4700, "小野", (0, 26)),
    (4100, 3400, "蓝BUFF", (0, -22)), (3400, 1800, "红BUFF", (0, -22)),
    (4850, 4250, "小野", (0, -22)), (4400, 1300, "小野", (0, -22)),
]
for cx0, cy0, label, (ox, oy) in camps:
    cx, cy = p(cx0, cy0)
    s = 13
    d.polygon([(cx, cy - s), (cx - s, cy + s * 0.8), (cx + s, cy + s * 0.8)],
              fill=C_NEUTRAL + (235,), outline=(255, 230, 170, 220))
    d.text((cx + ox, cy + oy), label, font=font(11), fill=(226, 200, 140), anchor="mm")

# ---- Boss ----
def star(cx, cy, r, col):
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        rad = r if i % 2 == 0 else r * 0.44
        pts.append((cx + rad * math.cos(ang), cy + rad * math.sin(ang)))
    d.polygon(pts, fill=col, outline=(255, 255, 255, 220))

for (bx0, by0), name, sub in [((2100, 2100), "主宰", "8:00 首刷"), ((3900, 3900), "暴君", "4:00 首刷")]:
    cx, cy = p(bx0, by0)
    d.ellipse([cx - 36, cy - 36, cx + 36, cy + 36], fill=C_RED + (26,), outline=C_RED + (130,), width=2)
    star(cx, cy, 22, C_GOLD)
    d.text((cx + 34, cy - 6), name, font=font(16, True), fill=C_GOLD, anchor="lm")
    d.text((cx + 34, cy + 11), sub, font=font(11), fill=C_DIM, anchor="lm")

# ---- 标注 ----
d.text((430, 2750), "上路", font=font(20, True), fill=(186, 202, 228), anchor="mm")
d.text((2900, 5020), "下路", font=font(20, True), fill=(186, 202, 228), anchor="mm")
d.text((3560, 2740), "中路", font=font(20, True), fill=(186, 202, 228), anchor="mm")
d.text((1300, 4520), "野区", font=font(13), fill=(148, 168, 198), anchor="mm")
d.text((4700, 1450), "野区", font=font(13), fill=(148, 168, 198), anchor="mm")

# 河道标注（沿河道方向旋转）
def rotated_text(base, xy, text, fnt, fill, angle=-45):
    box = fnt.getbbox(text)
    tw, th = box[2] - box[0] + 8, box[3] - box[1] + 8
    layer = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    ImageDraw.Draw(layer).text((4 - box[0], 4 - box[1]), text, font=fnt, fill=fill)
    layer = layer.rotate(angle, expand=True, resample=Image.BICUBIC)
    base.paste(layer, (int(xy[0] - layer.width / 2), int(xy[1] - layer.height / 2)), layer)

rotated_text(img, p(4650, 4650), "河道", font(16, True), (140, 215, 235, 235))

# 坐标
for tx, ty, txt, anch in [(0, 0, "(0,0)", "lt"), (6000, 0, "(6000,0)", "rt"),
                          (0, 6000, "(0,6000)", "lb"), (6000, 6000, "(6000,6000)", "rb")]:
    cx, cy = p(tx, ty)
    dx = 8 if "l" in anch else -8
    dy = 6 if "t" in anch else -6
    d.text((cx + dx, cy + dy), txt, font=font(11), fill=C_DIM, anchor=anch)

# 标题
d.text((CW / 2, 46), "《峡谷争锋》王者峡谷 · 6000×6000 对称地图", font=font(30, True), fill=C_TEXT, anchor="mm")
d.text((CW / 2, 82), "180° 点对称 ｜ 三路兵线 + 上下野区 + 河道双 Boss ｜ 蓝 = 玩家方，红 = 敌方",
       font=font(14), fill=C_DIM, anchor="mm")

# 图例
lx, ly = PAD, PAD + MAP_PX + 44
d.line([lx, ly - 14, lx + MAP_PX, ly - 14], fill=C_FRAME, width=1)
items = [
    ("tower_b", "蓝方防御塔"), ("tower_r", "红方防御塔"), ("crystal", "水晶"),
    ("fountain", "泉水 / 基地"), ("camp", "野区营地"), ("boss", "Boss（主宰 / 暴君）"),
    ("grass", "草丛"), ("lane", "兵线"), ("river", "河道"),
]
col_w = MAP_PX / 5
for i, (kind, label) in enumerate(items):
    cx = lx + (i % 5) * col_w + 18
    cy = ly + (i // 5) * 54
    if kind in ("tower_b", "tower_r"):
        col = C_BLUE if kind == "tower_b" else C_RED
        d.rectangle([cx - 8, cy - 8, cx + 8, cy + 8], fill=col, outline=(255, 255, 255))
    elif kind == "crystal":
        d.polygon([(cx, cy - 11), (cx + 11, cy), (cx, cy + 11), (cx - 11, cy)],
                  fill=C_BLUE, outline=(255, 255, 255))
    elif kind == "fountain":
        d.ellipse([cx - 11, cy - 11, cx + 11, cy + 11], outline=C_BLUE, width=2)
    elif kind == "camp":
        d.polygon([(cx, cy - 10), (cx - 10, cy + 8), (cx + 10, cy + 8)], fill=C_NEUTRAL)
    elif kind == "boss":
        star(cx, cy, 11, C_GOLD)
    elif kind == "grass":
        d.rounded_rectangle([cx - 12, cy - 8, cx + 12, cy + 8], radius=3, fill=C_GRASS,
                            outline=(120, 210, 160))
    elif kind == "lane":
        d.line([cx - 14, cy, cx + 14, cy], fill=C_LANE_EDGE, width=9)
    else:
        d.line([cx - 14, cy, cx + 14, cy], fill=C_RIVER_EDGE, width=9)
    d.text((cx + 24, cy), label, font=font(13), fill=C_TEXT, anchor="lm")

img.save("D:/AI/game/canyon-clash/峡谷地图_示意.png")
print("saved", img.size)
