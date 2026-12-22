# Ca Đêm 24/7

Game kinh dị 2.5D góc nhìn thứ nhất: bạn là nhân viên ca đêm (22:00–06:00) ở một cửa hàng xăng dầu Mỹ,
đứng sau quầy phân biệt khách thật với quái vật. Mỗi quái có một quy tắc riêng; làm sai là mất lỗi, 3 lỗi bị sa thải.

- Engine: Godot 4.8 (project trong `godot/`), đồ họa sprite pixel billboard trong cảnh 3D.
- Chạy: mở Godot 4.8 rồi nhập thư mục `godot/`, hoặc sửa đường dẫn trong `chay.bat`.

## Điều khiển
WASD đi · chuột nhìn · Space bán · R đuổi · E lau sàn / khóa-mở cửa · L đèn · C cúi ·
N rắc muối · U rút dây điện thoại · P tắt máy bơm · M giơ gương · T chỉ nhận thẻ · Tab sổ quy tắc · Q thoát

## Công cụ (`tools/`)
- `cutout_sheet.py`: tách nền magenta từ bảng 5 góc nhìn thành sprite riêng.
- `make_register.py`, `make_props.py`: vẽ máy tính tiền và đồ dùng trên quầy bằng pixel.
- `prompt-nhan-vat.md`: prompt tạo nhân vật.

## Quay clip tự động (bot)
Đặt biến môi trường `CADEM_BOT=1` (và `CADEM_CLOCK=3` để đồng hồ chạy nhanh) rồi chạy Godot với
`--write-movie out.avi --fixed-fps 30`.
