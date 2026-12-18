function [x, n, bang, q] = Lap(phi, a, b, saiSo, x0, nMax)
%LAP  Tìm nghiệm gần đúng bằng phương pháp lặp đơn x = phi(x).
%
%   [x, n, bang, q] = Lap(phi, a, b, saiSo)
%   [x, n, bang, q] = Lap(phi, a, b, saiSo, x0, nMax)
%
%   Phương trình f(x) = 0 được đưa về dạng tương đương x = phi(x) trên
%   khoảng phân ly [a, b].
%
%   Đầu vào
%     phi    : hàm lặp phi(x) (function handle)
%     a, b   : khoảng phân ly nghiệm, a < b
%     saiSo  : sai số cho phép epsilon > 0
%     x0     : giá trị ban đầu (mặc định x0 = (a + b)/2)
%     nMax   : số lần lặp tối đa (mặc định 1000)
%
%   Đầu ra
%     x      : nghiệm gần đúng
%     n      : số lần lặp
%     bang   : bảng các bước, mỗi hàng
%              [k, x_(k-1), x_k, |x_k - x_(k-1)|, sai số ước lượng]
%     q      : ước lượng q = max|phi'(x)| trên [a, b]
%
%   Thuật toán
%     x_k = phi(x_(k-1)),  k = 1, 2, ...
%     Điều kiện hội tụ: |phi'(x)| <= q < 1 với mọi x thuộc [a, b].
%     Đánh giá sai số:  |x_k - nghiệm| <= q/(1 - q) * |x_k - x_(k-1)|.
%     Dừng khi q/(1 - q) * |x_k - x_(k-1)| <= saiSo.
%     Nếu q >= 1 (không bảo đảm hội tụ) thì cảnh báo và dừng khi
%     |x_k - x_(k-1)| <= saiSo.
%
%   Ví dụ
%     [x, n] = Lap(@(x) (x + 1).^(1/3), 1, 2, 1e-4)

if nargin < 5 || isempty(x0)
    x0 = (a + b) / 2;
end
if nargin < 6 || isempty(nMax)
    nMax = 1000;
end
if ~(isscalar(a) && isscalar(b) && isfinite(a) && isfinite(b) && a < b)
    error('Lap:khoang', 'Khoảng [a, b] không hợp lệ: cần a < b.');
end
if ~(isscalar(saiSo) && isfinite(saiSo) && saiSo > 0)
    error('Lap:saiSo', 'Sai số cho phép phải là một số dương.');
end

q = uocLuongQ(phi, a, b);
if q < 1
    heSo = q / (1 - q);
else
    heSo = 1;
    warning('Lap:khongHoiTu', ...
        ['Ước lượng max|phi''(x)| = %.4g >= 1 trên [a, b]: không bảo đảm ' ...
         'phép lặp hội tụ.'], q);
end

bang = zeros(0, 5);
xCu = x0;
x = x0;
for n = 1:nMax
    x = phi(xCu);
    if ~(isscalar(x) && isreal(x) && isfinite(x))
        error('Lap:phanKy', ...
            ['Không tính được x_%d = phi(x_%d): phép lặp phân kỳ hoặc ' ...
             'phi(x) không xác định tại x = %.6g.'], n, n - 1, xCu);
    end
    d = abs(x - xCu);
    bang(n, :) = [n, xCu, x, d, heSo * d];
    if heSo * d <= saiSo
        return
    end
    if abs(x) > 1e10
        error('Lap:phanKy', 'Dãy lặp tăng không giới hạn: phép lặp phân kỳ.');
    end
    xCu = x;
end
warning('Lap:nMax', 'Đã lặp %d lần nhưng chưa đạt sai số yêu cầu.', nMax);
end

function q = uocLuongQ(phi, a, b)
% Ước lượng q = max|phi'(x)| trên [a, b] bằng sai phân trung tâm.
t = linspace(a, b, 401);
h = 1e-6 * max(1, max(abs([a, b])));
d = (giaTriTrenLuoi(phi, t + h) - giaTriTrenLuoi(phi, t - h)) / (2 * h);
d = d(isfinite(d) & imag(d) == 0);
if isempty(d)
    q = Inf;
else
    q = max(abs(d));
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
