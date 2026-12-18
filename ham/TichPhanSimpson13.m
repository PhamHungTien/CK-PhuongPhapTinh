function [I, xn, yn] = TichPhanSimpson13(varargin)
%TICHPHANSIMPSON13  Tính gần đúng tích phân bằng công thức Simpson 1/3.
%
%   I = TichPhanSimpson13(x, y)        % từ bảng dữ liệu cách đều
%   I = TichPhanSimpson13(f, a, b, N)  % từ hàm số f trên [a, b], N đoạn chia
%   [I, xn, yn] = TichPhanSimpson13(...)
%
%   Điều kiện: N chẵn, các mốc cách đều với bước h = (b - a)/N.
%   Công thức (thay f bằng parabol trên từng cặp đoạn):
%       I ~ h/3 . [y_0 + 4(y_1 + y_3 + ... + y_(N-1))
%                      + 2(y_2 + y_4 + ... + y_(N-2)) + y_N]
%   Sai số: |R| <= (b - a) h^4 M4 / 180, với M4 = max|f''''(x)|.
%
%   Ví dụ
%     I = TichPhanSimpson13(@(x) sin(x), 0, pi, 6)

[xn, yn] = LayMauTichPhan(varargin{:});
N = numel(xn) - 1;
if mod(N, 2) ~= 0
    error('TichPhanSimpson13:N', 'Simpson 1/3 cần số đoạn N chẵn (hiện N = %d).', N);
end
h = kiemTraCachDeu(xn, 'Simpson 1/3');
I = h / 3 * (yn(1) + 4 * sum(yn(2:2:N)) + 2 * sum(yn(3:2:N - 1)) + yn(N + 1));
end

function h = kiemTraCachDeu(xn, ten)
buoc = diff(xn);
h = buoc(1);
if max(abs(buoc - h)) > 1e-9 * max(1, abs(h))
    error('TichPhan:khongCachDeu', '%s cần các mốc x cách đều.', ten);
end
end
