function [x, n, bang] = ChiaDoi(f, a, b, saiSo, nMax)
%CHIADOI  Tìm nghiệm gần đúng của f(x) = 0 bằng phương pháp chia đôi.
%
%   [x, n, bang] = ChiaDoi(f, a, b, saiSo)
%   [x, n, bang] = ChiaDoi(f, a, b, saiSo, nMax)
%
%   Đầu vào
%     f      : hàm số f(x) (function handle), liên tục trên [a, b]
%     a, b   : khoảng phân ly nghiệm, a < b và f(a).f(b) < 0
%     saiSo  : sai số cho phép epsilon > 0
%     nMax   : số lần lặp tối đa (mặc định 1000)
%
%   Đầu ra
%     x      : nghiệm gần đúng (trung điểm của khoảng cuối cùng)
%     n      : số lần lặp (số lần chia đôi khoảng)
%     bang   : bảng các bước, mỗi hàng [k, a_k, b_k, c_k, f(c_k), (b_k - a_k)/2]
%
%   Thuật toán
%     Lặp: c = (a + b)/2.
%       Nếu f(a).f(c) < 0 thì nghiệm nằm trong [a, c]: gán b = c.
%       Ngược lại nghiệm nằm trong [c, b]: gán a = c.
%     Vì |c - nghiệm| <= (b - a)/2 nên dừng khi (b - a)/2 <= saiSo
%     (hoặc khi f(c) = 0, lúc đó c là nghiệm đúng).
%
%   Ví dụ
%     [x, n] = ChiaDoi(@(x) x.^3 - x - 1, 1, 2, 1e-4)

if nargin < 5 || isempty(nMax)
    nMax = 1000;
end
if ~(isscalar(a) && isscalar(b) && isfinite(a) && isfinite(b) && a < b)
    error('ChiaDoi:khoang', 'Khoảng [a, b] không hợp lệ: cần a < b.');
end
if ~(isscalar(saiSo) && isfinite(saiSo) && saiSo > 0)
    error('ChiaDoi:saiSo', 'Sai số cho phép phải là một số dương.');
end

fa = f(a);
fb = f(b);
if ~(isreal(fa) && isreal(fb) && isfinite(fa) && isfinite(fb))
    error('ChiaDoi:giaTri', 'Không tính được f(a) hoặc f(b) (giá trị không xác định).');
end

bang = zeros(0, 6);
if fa == 0
    x = a; n = 0;
    return
end
if fb == 0
    x = b; n = 0;
    return
end
if sign(fa) == sign(fb)
    error('ChiaDoi:cungDau', ...
        ['f(a) = %.6g và f(b) = %.6g cùng dấu nên [a, b] không phải ' ...
         'khoảng phân ly nghiệm.'], fa, fb);
end

for n = 1:nMax
    c = (a + b) / 2;
    fc = f(c);
    bang(n, :) = [n, a, b, c, fc, (b - a) / 2];
    if fc == 0 || (b - a) / 2 <= saiSo
        x = c;
        return
    end
    if sign(fa) * sign(fc) < 0
        b = c;           % nghiệm nằm trong [a, c]
    else
        a = c;           % nghiệm nằm trong [c, b]
        fa = fc;
    end
end
x = c;
warning('ChiaDoi:nMax', 'Đã lặp %d lần nhưng chưa đạt sai số yêu cầu.', nMax);
end
