function [I, xn, yn] = TichPhanHinhThang(varargin)
%TICHPHANHINHTHANG  Tính gần đúng tích phân bằng công thức hình thang.
%
%   I = TichPhanHinhThang(x, y)        % từ bảng dữ liệu (x_i, y_i)
%   I = TichPhanHinhThang(f, a, b, N)  % từ hàm số f trên [a, b], N đoạn chia
%   [I, xn, yn] = TichPhanHinhThang(...)  % kèm các mốc đã dùng
%
%   Công thức hình thang tổng quát (mốc cách đều, h = (b - a)/N):
%       I ~ h/2 . [y_0 + 2(y_1 + y_2 + ... + y_(N-1)) + y_N]
%   Với dữ liệu không cách đều, cộng diện tích từng hình thang:
%       I ~ sum (x_(i+1) - x_i)(y_i + y_(i+1))/2
%   (khi cách đều, hai cách viết cho cùng một kết quả).
%   Sai số: |R| <= (b - a) h^2 M2 / 12, với M2 = max|f''(x)|.
%
%   Ví dụ
%     I = TichPhanHinhThang(@(x) sin(x), 0, pi, 6)

[xn, yn] = LayMauTichPhan(varargin{:});
h = diff(xn);
I = sum(h .* (yn(1:end - 1) + yn(2:end)) / 2);
end
