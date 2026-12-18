function [x, n, bang, x0, uocLuong] = TiepTuyen(f, df, d2f, a, b, saiSo, nMax)
%TIEPTUYEN  Tìm nghiệm gần đúng bằng phương pháp Newton (tiếp tuyến).
%
%   [x, n, bang, x0, uocLuong] = TiepTuyen(f, df, d2f, a, b, saiSo)
%   [x, n, bang, x0, uocLuong] = TiepTuyen(f, df, d2f, a, b, saiSo, nMax)
%
%   Đầu vào
%     f, df, d2f : hàm f(x) và các đạo hàm f'(x), f''(x) (function handle)
%     a, b       : khoảng phân ly nghiệm, a < b và f(a).f(b) < 0
%     saiSo      : sai số cho phép epsilon > 0
%     nMax       : số lần lặp tối đa (mặc định 100)
%
%   Đầu ra
%     x        : nghiệm gần đúng
%     n        : số lần lặp
%     bang     : bảng các bước, mỗi hàng
%                [k, x_(k-1), f(x_(k-1)), f'(x_(k-1)), x_k, |x_k - x_(k-1)|]
%     x0       : điểm xuất phát đã chọn
%     uocLuong : đánh giá sai số |f(x)|/m1 với m1 = min|f'(x)| trên [a, b]
%
%   Thuật toán
%     Chọn x0 theo điều kiện Fourier: x0 = a hoặc x0 = b sao cho
%     f(x0).f''(x0) > 0 (nếu không có thì lấy trung điểm (a + b)/2).
%     Lặp: x_k = x_(k-1) - f(x_(k-1)) / f'(x_(k-1)).
%     Dừng khi |x_k - x_(k-1)| <= saiSo.
%
%   Ví dụ
%     f = @(x) x.^3 - x - 1; df = @(x) 3*x.^2 - 1; d2f = @(x) 6*x;
%     [x, n] = TiepTuyen(f, df, d2f, 1, 2, 1e-6)

if nargin < 7 || isempty(nMax)
    nMax = 100;
end
if ~(isscalar(a) && isscalar(b) && isfinite(a) && isfinite(b) && a < b)
    error('TiepTuyen:khoang', 'Khoảng [a, b] không hợp lệ: cần a < b.');
end
if ~(isscalar(saiSo) && isfinite(saiSo) && saiSo > 0)
    error('TiepTuyen:saiSo', 'Sai số cho phép phải là một số dương.');
end

fa = f(a);
fb = f(b);
if ~(isreal(fa) && isreal(fb) && isfinite(fa) && isfinite(fb))
    error('TiepTuyen:giaTri', 'Không tính được f(a) hoặc f(b) (giá trị không xác định).');
end

bang = zeros(0, 6);
uocLuong = 0;
if fa == 0
    x = a; x0 = a; n = 0;
    return
end
if fb == 0
    x = b; x0 = b; n = 0;
    return
end
if sign(fa) == sign(fb)
    error('TiepTuyen:cungDau', ...
        ['f(a) = %.6g và f(b) = %.6g cùng dấu nên [a, b] không phải ' ...
         'khoảng phân ly nghiệm.'], fa, fb);
end

% Chọn điểm xuất phát theo điều kiện Fourier
if fa * d2f(a) > 0
    x0 = a;
elseif fb * d2f(b) > 0
    x0 = b;
else
    x0 = (a + b) / 2;
end

xCu = x0;
x = x0;
daDatSaiSo = false;
for n = 1:nMax
    fx = f(xCu);
    dfx = df(xCu);
    if ~isfinite(dfx) || dfx == 0
        error('TiepTuyen:daoHamBangKhong', ...
            'f''(x) = 0 (hoặc không xác định) tại x = %.6g nên không thể tiếp tục.', xCu);
    end
    x = xCu - fx / dfx;
    if ~(isreal(x) && isfinite(x))
        error('TiepTuyen:phanKy', 'Phép lặp Newton phân kỳ tại bước %d.', n);
    end
    bang(n, :) = [n, xCu, fx, dfx, x, abs(x - xCu)];
    if abs(x - xCu) <= saiSo
        daDatSaiSo = true;
        break
    end
    xCu = x;
end
if ~daDatSaiSo
    warning('TiepTuyen:nMax', 'Đã lặp %d lần nhưng chưa đạt sai số yêu cầu.', nMax);
end

% Đánh giá sai số theo định lý giá trị trung bình: |x - nghiệm| <= |f(x)|/m1
t = linspace(a, b, 401);
d = giaTriTrenLuoi(df, t);
m1 = min(abs(d));
if m1 > 0
    uocLuong = abs(f(x)) / m1;
else
    uocLuong = NaN;
end
end

function v = giaTriTrenLuoi(f, t)
% Tính f tại mọi phần tử của t, kể cả khi f chưa được vector hóa.
try
    v = f(t);
    if ~isequal(size(v), size(t))
        if isscalar(v)
            v = v + zeros(size(t));
        else
            v = arrayfun(f, t);
        end
    end
catch
    v = arrayfun(f, t);
end
end
