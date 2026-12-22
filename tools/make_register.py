"""Ve may tinh tien pixel (nhin tu phia nhan vien) -> godot/assets/sprites/register.png"""
import sys
from PIL import Image, ImageDraw

W, H = 56, 46
im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
d = ImageDraw.Draw(im)

def rect(x0, y0, x1, y1, c):
    d.rectangle([x0, y0, x1, y1], fill=c)

# giay hoa don
rect(40, 0, 46, 10, "#e9e6da")
for y in (2, 4, 6, 8):
    rect(41, y, 45, y, "#a9a597")
rect(40, 10, 46, 10, "#cfcbbd")
# than tren + man hinh
rect(6, 8, 42, 24, "#2f353d")
rect(6, 8, 42, 9, "#4a525e")
rect(9, 11, 39, 21, "#0e2616")
rect(9, 11, 39, 11, "#1b4a2c")
FONT = {
 "0": ["111","101","101","101","111"], "1": ["010","110","010","010","111"],
 "2": ["111","001","111","100","111"], "3": ["111","001","111","001","111"],
 "4": ["101","101","111","001","001"], "5": ["111","100","111","001","111"],
 "$": ["011","110","111","011","110"], ".": ["000","000","000","000","010"],
}
x = 12
for ch in "$4.50":
    g = FONT[ch]
    for r, row in enumerate(g):
        for c, v in enumerate(row):
            if v == "1":
                d.point((x + c, 13 + r), fill="#7dff9a")
    x += 4 if ch != "." else 3
rect(34, 13, 37, 13, "#2f7a48")
rect(34, 15, 37, 15, "#2f7a48")
# than may
rect(3, 24, 53, 35, "#3a414b")
rect(3, 24, 53, 25, "#5a6472")
rect(3, 34, 53, 35, "#252a31")
# ban phim
for r in range(3):
    for c in range(8):
        col = "#8d98a8"
        if c == 7 and r == 2: col = "#4caf62"
        if c == 7 and r == 0: col = "#c0453d"
        x0 = 6 + c * 5
        y0 = 27 + r * 3
        rect(x0, y0, x0 + 3, y0 + 1, col)
# ngan keo mo
rect(2, 36, 54, 45, "#20252b")
rect(4, 37, 52, 44, "#14181d")
for i in range(5):               # tien giay
    rect(6 + i * 2, 38 + (i % 2), 30 + i, 40 + (i % 2), "#6fae6f")
rect(8, 39, 28, 39, "#8fcf8f")
for i, cx in enumerate((34, 38, 42, 46)):   # xu
    rect(cx, 41, cx + 2, 43, "#d9b44a")
    rect(cx, 41, cx + 2, 41, "#f3d46a")
rect(22, 36, 34, 36, "#444c57")

# vien toi 1px
px = im.load()
out = im.copy()
op = out.load()
for yy in range(H):
    for xx in range(W):
        if px[xx, yy][3] == 0:
            for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)):
                nx, ny = xx + dx, yy + dy
                if 0 <= nx < W and 0 <= ny < H and px[nx, ny][3] > 0:
                    op[xx, yy] = (14, 17, 21, 255)
                    break
out.save(sys.argv[1] if len(sys.argv) > 1 else "register.png")
print("ok")
