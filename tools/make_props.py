"""Ve do dung tren quay (pixel) -> godot/assets/sprites/*.png"""
import sys, os
from PIL import Image, ImageDraw

out = sys.argv[1]

def finish(im, name):
    W, H = im.size
    px = im.load()
    o = im.copy(); op = o.load()
    for y in range(H):
        for x in range(W):
            if px[x, y][3] == 0:
                for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)):
                    nx, ny = x+dx, y+dy
                    if 0 <= nx < W and 0 <= ny < H and px[nx, ny][3] > 0:
                        op[x, y] = (14, 17, 21, 255); break
    o.save(os.path.join(out, name))

def R(d, x0, y0, x1, y1, c): d.rectangle([x0, y0, x1, y1], fill=c)

# may ca phe 30x44
im = Image.new("RGBA", (30, 44), (0,0,0,0)); d = ImageDraw.Draw(im)
R(d, 3, 2, 26, 30, "#2b3038"); R(d, 3, 2, 26, 4, "#444c58"); R(d, 3, 28, 26, 30, "#1b1f25")
R(d, 6, 7, 23, 14, "#14181d"); R(d, 7, 8, 12, 9, "#ff3b30"); R(d, 15, 8, 18, 9, "#7dff9a"); R(d, 20, 8, 22, 9, "#e8c24a")
R(d, 11, 16, 18, 19, "#0e1013")                     # voi
R(d, 5, 20, 24, 27, "#1d2127")
R(d, 9, 31, 20, 40, "#e8e4d6"); R(d, 9, 31, 20, 32, "#cfcabb"); R(d, 11, 33, 18, 35, "#6a4a2e")  # coc
R(d, 3, 41, 26, 43, "#1b1f25")
finish(im, "prop_coffee.png")

# man hinh camera 34x30
im = Image.new("RGBA", (34, 30), (0,0,0,0)); d = ImageDraw.Draw(im)
R(d, 1, 1, 32, 22, "#8b9096"); R(d, 1, 1, 32, 2, "#a7acb2"); R(d, 1, 21, 32, 22, "#6c7075")
R(d, 4, 4, 29, 19, "#0f3038")
for y in range(4, 20, 2): R(d, 4, y, 29, y, "#164650")
R(d, 16, 4, 17, 19, "#0a2026"); R(d, 4, 11, 29, 12, "#0a2026")
R(d, 7, 14, 8, 17, "#5fd4e4"); R(d, 21, 6, 22, 9, "#5fd4e4"); R(d, 24, 15, 26, 18, "#5fd4e4")
R(d, 27, 20, 28, 20, "#ff3b30")
R(d, 11, 23, 22, 25, "#6c7075"); R(d, 7, 26, 26, 29, "#51555a")
finish(im, "prop_monitor.png")

# tu keo keo ben khach 50x22
im = Image.new("RGBA", (50, 22), (0,0,0,0)); d = ImageDraw.Draw(im)
R(d, 1, 1, 48, 20, "#2a3540"); R(d, 2, 2, 47, 19, "#1b242d")
cols = ["#e8453c","#f2b134","#5bc0eb","#9bc53d","#c264d6","#ff8fab","#f4f1de"]
for r in range(2):
    for k in range(10):
        R(d, 3 + k*4.5//1, 4 + r*8, 3 + k*4.5//1 + 3, 10 + r*8, cols[(k+r*3) % 7])
R(d, 1, 1, 48, 2, "#9fb4c4"); R(d, 1, 19, 48, 20, "#6d7f8e")
R(d, 6, 3, 14, 3, "#d9eaf5")
finish(im, "prop_candy.png")

# hu tien boa 14x18
im = Image.new("RGBA", (14, 18), (0,0,0,0)); d = ImageDraw.Draw(im)
R(d, 2, 2, 11, 16, "#9fc4cf"); R(d, 3, 3, 10, 15, "#4e6a74")
R(d, 3, 11, 10, 15, "#d9b44a"); R(d, 4, 9, 6, 10, "#6fae6f"); R(d, 7, 12, 9, 12, "#f3d46a")
R(d, 1, 0, 12, 2, "#c8d4dc"); R(d, 5, 6, 8, 7, "#e8e4d6")
finish(im, "prop_jar.png")

# ke keo cao 16x8 (hop thuoc / banh nho tren quay)
print("ok")
