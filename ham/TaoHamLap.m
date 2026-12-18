function [phi, moTa, M] = TaoHamLap(f, df, a, b, chuoiF)
%TAOHAMLAP  Tự tạo hàm lặp phi(x) = x - f(x)/M cho phương pháp lặp.
%
%   [phi, moTa, M] = TaoHamLap(f, df, a, b, chuoiF)
%
%   Khi người dùng không nhập phi(x), ta đưa f(x) = 0 về dạng
%       x = phi(x) = x - f(x)/M,
%   với M = max|f'(x)| trên [a, b] và M mang dấu của f'(x).
%   Nếu f'(x) không đổi dấu và 0 < m1 <= |f'(x)| <= M1 trên [a, b] thì
%       phi'(x) = 1 - f'(x)/M  nằm trong  [0, 1 - m1/M1],
%   nên |phi'(x)| < 1 và phép lặp hội tụ.
%
%   Đầu vào
%     f, df  : hàm f(x) và đạo hàm f'(x) (function handle)
%     a, b   : khoảng phân ly nghiệm
%     chuoiF : (tùy chọn) biểu thức f(x) dạng chuỗi để in mô tả phi(x)
%
%   Đầu ra
%     phi    : hàm lặp phi(x)
%     moTa   : chuỗi mô tả phi(x)
%     M      : hằng số M đã chọn

if nargin < 5
    chuoiF = 'f(x)';
end
t = linspace(a, b, 401);
d = giaTriTrenLuoi(df, t);
d = d(isfinite(d));
if isempty(d)
    error('TaoHamLap:daoHam', 'Không tính được f''(x) trên [a, b].');
end
if any(d == 0) || any(sign(d) ~= sign(d(1)))
    warning('TaoHamLap:doiDau', ...
        ['f''(x) đổi dấu hoặc bằng 0 trên [a, b]: hàm lặp tự tạo không ' ...
         'bảo đảm hội tụ, nên thu hẹp khoảng phân ly.']);
end
M = sign(d(1)) * max(abs(d));
if M == 0
    error('TaoHamLap:M', 'f''(x) = 0 trên cả khoảng [a, b], không tạo được hàm lặp.');
end
phi = @(x) x - f(x) / M;
moTa = sprintf('x - (%s)/(%.10g)', chuoiF, M);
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
