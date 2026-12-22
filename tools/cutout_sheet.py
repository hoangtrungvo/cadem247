"""Tách bảng 5 góc nhìn (nền magenta) thành 5 PNG trong suốt, cùng tỉ lệ.

    python cutout_sheet.py <thư mục ảnh nguồn> <thư mục xuất>

Mỗi bảng: trước, chéo-trước, ngang, chéo-sau, sau  ->  <tên>_0.png ... <tên>_4.png
Ảnh đơn (không phải bảng) -> <tên>_0.png.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

SHEETS = {
    43: "woman", 44: "dogwalker", 45: "cop", 46: "capman", 47: "jerry",
    48: "raincoat", 49: "trench", 50: "deer", 51: "zombie", 53: "longneck",
    54: "porcelain", 55: "blankcap", 56: "skeleton", 57: "eyecoat",
}
SINGLES = {}
YMAX = {"capman": 0.67}     # bảng có chữ chú thích dưới chân


def foreground(path: Path, ymax=0.92):
    a = np.array(Image.open(path).convert("RGBA")).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    bg = (r > 170) & (b > 170) & (g < r - 70) & (g < b - 70)
    fg = ~bg
    h = fg.shape[0]
    fg[int(h * ymax):, :] = False          # logo ngôi sao Gemini ở góc dưới
    fg = ndimage.binary_opening(fg, iterations=1)
    tint = (r > 120) & (b > 120) & (g < np.minimum(r, b) - 14)
    return a, fg, tint


def finish(a, keep, tint):
    edge = keep & ~ndimage.binary_erosion(keep, iterations=3)
    keep = keep & ~(edge & tint)
    keep = ndimage.binary_opening(keep, iterations=1)
    return keep


def split_columns(fg, n=5):
    occ = fg.any(axis=0)
    xs = np.where(occ)[0]
    runs = []
    s = p = xs[0]
    for x in xs[1:]:
        if x - p > 1:
            runs.append([s, p])
            s = x
        p = x
    runs.append([s, p])
    while len(runs) > n:                    # gộp khe hẹp nhất
        gaps = [runs[i + 1][0] - runs[i][1] for i in range(len(runs) - 1)]
        i = int(np.argmin(gaps))
        runs[i][1] = runs[i + 1][1]
        del runs[i + 1]
    return runs


def clean_piece(a, fg, tint, x0, x1):
    mask = np.zeros_like(fg)
    mask[:, x0:x1 + 1] = fg[:, x0:x1 + 1]
    labels, k = ndimage.label(mask)
    sizes = ndimage.sum(mask, labels, range(1, k + 1))
    big = sizes.max()
    keep = np.isin(labels, [i + 1 for i, s in enumerate(sizes) if s > big * 0.01])
    return finish(a, keep, tint)


def save(a, keep, box, dst):
    out = a.copy()
    out[..., 3] = np.where(keep, 255, 0)
    im = Image.fromarray(out.astype("uint8"), "RGBA")
    ys, xs = np.where(keep)
    return im, ys.min(), ys.max(), xs.min(), xs.max()


def do_sheet(src: Path, name: str, outdir: Path):
    a, fg, tint = foreground(src, YMAX.get(name, 0.92))
    runs = split_columns(fg)
    pieces = []
    for x0, x1 in runs:
        keep = clean_piece(a, fg, tint, max(0, x0 - 2), x1 + 2)
        pieces.append(save(a, keep, None, None))
    # cùng một mốc chân: cắt theo đáy chung của cả bảng, đầu theo đỉnh chung
    top = min(p[1] for p in pieces)
    bottom = max(p[2] for p in pieces)
    for i, (im, y0, y1, x0, x1) in enumerate(pieces):
        crop = im.crop((x0, top, x1 + 1, bottom + 1))
        crop.save(outdir / f"{name}_{i}.png")
    print(name, len(pieces), "views", (bottom - top + 1), "px tall")


def do_single(src: Path, name: str, outdir: Path):
    a, fg, tint = foreground(src)
    labels, k = ndimage.label(fg)
    sizes = ndimage.sum(fg, labels, range(1, k + 1))
    keep = labels == (int(np.argmax(sizes)) + 1)
    keep = finish(a, keep, tint)
    im, y0, y1, x0, x1 = save(a, keep, None, None)
    im.crop((x0, y0, x1 + 1, y1 + 1)).save(outdir / f"{name}_0.png")
    print(name, "single", y1 - y0 + 1, "px tall")


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    sd, od = Path(sys.argv[1]), Path(sys.argv[2])
    od.mkdir(parents=True, exist_ok=True)
    for idx, name in SHEETS.items():
        p = sd / f"{idx}.webp"
        if p.exists():
            do_sheet(p, name, od)
    for idx, name in SINGLES.items():
        p = sd / f"{idx}.webp"
        if p.exists():
            do_single(p, name, od)


if __name__ == "__main__":
    main()
