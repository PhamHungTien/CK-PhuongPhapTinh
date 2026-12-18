# CK-PhuongPhapTinh

Ứng dụng MATLAB App Designer giải các bài toán Phương pháp tính: tìm nghiệm, nội suy, hồi quy, đạo hàm và tích phân.
Đồ án cuối kỳ môn **Phương pháp tính và MATLAB**, Khoa Điện tử - Viễn thông, Trường Đại học Khoa học Tự nhiên, ĐHQG-HCM.

| TT | Họ và tên | MSSV | Lớp |
|---:|---|---|---|
| 1 | Phạm Hùng Tiến (nhóm trưởng) | 24207043 | 24DTV_DKD3 |
| 2 | Trần Thái Nguyên | 24207029 | 24DTV_DKD3 |
| 3 | Lê Quang Bảo Trung | 24207111 | 24DTV_DKD3 |

## Chức năng

Ứng dụng `UngDungPPT.mlapp` có 6 tab, mỗi tab là một chủ đề:

| Tab | Phương pháp | Hàm (thư mục `ham/`) |
|---|---|---|
| Nghiệm | Chia đôi, lặp đơn, Newton (tiếp tuyến); vẽ đồ thị f(x) | `ChiaDoi`, `Lap`, `TaoHamLap`, `TiepTuyen` |
| Nội suy | Đa thức nội suy Newton (tỷ sai phân), Lagrange; tính giá trị nội suy | `NoiSuyNewton`, `NoiSuyLagrange` |
| Hồi quy | Tuyến tính, hàm mũ a·b^x, mũ e a·e^(bx), lũy thừa a·x^b, logarit a + b·ln x | `BinhPhuongToiThieu`, `HeSoXacDinh`, `HoiQuyTuyenTinh`, `HoiQuyHamMu`, `HoiQuyMuE`, `HoiQuyLuyThua`, `HoiQuyLogarit` |
| Đạo hàm | Xấp xỉ tiến, lùi, trung tâm; sai số O(h), O(h²), O(h⁴); từ dữ liệu x, y hoặc từ hàm số | `DaoHamDuLieu`, `DaoHamHamSo` |
| Tích phân | Hình thang, Simpson 1/3, Simpson 3/8; từ dữ liệu x, y hoặc từ hàm số | `TichPhanHinhThang`, `TichPhanSimpson13`, `TichPhanSimpson38`, `LayMauTichPhan` |
| Giới thiệu nhóm | Thành viên, nhiệm vụ, mô tả ứng dụng | |

## Cấu trúc thư mục

```
UngDungPPT.mlapp   ứng dụng App Designer (giao diện + callback)
ham/               mỗi phương pháp là một hàm riêng
tienich/           hàm phụ: đọc dữ liệu, đọc hàm số, in đa thức, định dạng số
kiemthu/           KiemThu.m (so sánh với fzero, polyfit, integral, trapz, gradient)
                   XuatHinhMinhHoa.m (chạy app với dữ liệu mẫu, lưu ảnh từng tab)
```

## Cách chạy

1. Mở MATLAB (đã chạy thử trên R2026b; nên dùng R2021a trở lên), chuyển *Current Folder* tới thư mục này.
2. Mở `UngDungPPT.mlapp` trong App Designer rồi bấm **Run**, hoặc gõ `UngDungPPT` trong Command Window.
3. Ứng dụng tự thêm `ham/` và `tienich/` vào đường dẫn khi khởi động.

Symbolic Math Toolbox là tùy chọn: nếu có, đạo hàm f'(x), f''(x) cho phương pháp Newton và giá trị đạo hàm đúng ở tab Đạo hàm được tính chính xác; nếu không, ứng dụng dùng sai phân trung tâm với bước rất nhỏ.

Cách nhập: dãy số như `1 2 3 4`, `1, 2, 3` hoặc `0:0.25:1` (dấu thập phân là dấu chấm); hàm số theo biến `x` như `x^3 - x - 1`, `exp(-x) - x`, `ln(x) + 2x`, `x^3 = x + 1`.

## Kiểm thử

```matlab
cd kiemthu
KiemThu          % in bảng Đạt/Không đạt, lưu ket_qua/kiem_thu.txt và .json
XuatHinhMinhHoa  % lưu ảnh từng tab vào kiemthu/hinh
```

## Quy trình làm việc nhóm trên GitHub

- Nhánh `main` luôn chạy được; mỗi người làm trên nhánh riêng theo tab được phân công (`tab-nghiem`, `tab-noisuy-hoiquy`, `tab-daoham-tichphan`).
- Mỗi hàm phương pháp nằm trong một file riêng ở `ham/`, nên các thành viên ít khi sửa chung một file.
- Trước khi gộp vào `main`: chạy `KiemThu` và mở app kiểm tra tab của mình, rồi nhờ một thành viên khác xem lại thay đổi trước khi gộp.
