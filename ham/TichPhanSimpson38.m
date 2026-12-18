function [I, xn, yn] = TichPhanSimpson38(varargin)
%TICHPHANSIMPSON38  Tính gần đúng tích phân bằng công thức Simpson 3/8.
%
%   I = TichPhanSimpson38(x, y)        % từ bảng dữ liệu cách đều
%   I = TichPhanSimpson38(f, a, b, N)  % từ hàm số f trên [a, b], N đoạn chia
%   [I, xn, yn] = TichPhanSimpson38(...)
%
%   Điều kiện: N chia hết cho 3, các mốc cách đều với bước h = (b - a)/N.
%   Công thức (thay f bằng đa thức bậc ba trên từng nhóm 3 đoạn):
%       I ~ 3h/8 . [y_0 + 3(y_1 + y_2) + 2y_3 + 3(y_4 + y_5) + 2y_6 + ...
%                   + 3(y_(N-2) + y_(N-1)) + y_N]
%   Sai số: |R| <= (b - a) h^4 M4 / 80, với M4 = max|f''''(x)|.
%
%   Ví dụ
%     I = TichPhanSimpson38(@(x) sin(x), 0, pi, 6)

[xn, yn] = LayMauTichPhan(varargin{:});
N = numel(xn) - 1;
if mod(N, 3) ~= 0
    error('TichPhanSimpson38:N', 'Simpson 3/8 cần số đoạn N chia hết cho 3 (hiện N = %d).', N);
end
h = kiemTraCachDeu(xn, 'Simpson 3/8');
w = 3 * ones(1, N + 1);      % trọng số: 1, 3, 3, 2, 3, 3, 2, ..., 3, 3, 1
w(4:3:N) = 2;
w([1, N + 1]) = 1;
I = 3 * h / 8 * sum(w .* yn);
end

function h = kiemTraCachDeu(xn, ten)
buoc = diff(xn);
h = buoc(1);
if max(abs(buoc - h)) > 1e-9 * max(1, abs(h))
    error('TichPhan:khongCachDeu', '%s cần các mốc x cách đều.', ten);
end
end
