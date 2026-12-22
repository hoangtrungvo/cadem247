"""Tách nền magenta (#FF00FF) khỏi sprite, cắt sát viền, lưu PNG trong suốt.

    python cutout.py <thư mục ảnh nguồn> <thư mục xuất>

Quy tắc đặt tên nằm trong NAMES (số thứ tự file nguồn -> tên sprite).
Chỉ giữ thành phần liên thông lớn nhất, nên logo ngôi sao của Gemini ở góc bị bỏ.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

NAMES = {
    2: "clerk", 3: "dog", 4: "mask", 5: "grin", 6: "queue", 7: "mute",
    8: "siren", 9: "shadow", 10: "operator", 11: "owner", 12: "pump",
}


def cutout(src: Path, dst: Path):
    im = Image.open(src).convert("RGBA")
    a = np.array(im).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # Magenta: đỏ và xanh dương cao, xanh lá thấp hơn hẳn cả hai.
    bg = (r > 170) & (b > 170) & (g < r - 70) & (g < b - 70)
    fg = ~bg
    # Bỏ chấm nhiễu, giữ vật thể lớn nhất.
    fg = ndimage.binary_opening(fg, iterations=1)
    labels, n = ndimage.label(fg)
    if n == 0:
        raise RuntimeError(f"{src.name}: không có vật thể")
    sizes = ndimage.sum(fg, labels, range(1, n + 1))
    keep = labels == (int(np.argmax(sizes)) + 1)
    # Không lấp lỗ: vùng magenta kẹt giữa tay và thân phải trong suốt.
    # Gần viền (trong 4 px): pixel còn sắc hồng (viền khử răng cưa) -> bỏ.
    edge = keep & ~ndimage.binary_erosion(keep, iterations=4)
    tint = (r > 120) & (b > 120) & (g < np.minimum(r, b) - 14)
    keep &= ~(edge & tint)
    keep = ndimage.binary_opening(keep, iterations=1)
    a[..., 3] = np.where(keep, 255, 0)
    out = Image.fromarray(a.astype("uint8"), "RGBA")
    box = out.getbbox()
    out = out.crop(box)
    dst.parent.mkdir(parents=True, exist_ok=True)
    out.save(dst)
    return out.size


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    src_dir, out_dir = Path(sys.argv[1]), Path(sys.argv[2])
    for idx, name in NAMES.items():
        src = src_dir / f"{idx}.webp"
        if not src.exists():
            print(f"bỏ qua {src.name} (không có)")
            continue
        size = cutout(src, out_dir / f"{name}.png")
        print(f"{src.name} -> {name}.png {size[0]}x{size[1]}")


if __name__ == "__main__":
    main()
