function [a, b] = BinhPhuongToiThieu(X, Y)
%BINHPHUONGTOITHIEU  Tìm a, b để Y ~ a + b.X theo phương pháp bình phương tối thiểu.
%
%   [a, b] = BinhPhuongToiThieu(X, Y)
%
%   Cực tiểu hóa S(a, b) = sum (Y_i - a - b.X_i)^2. Cho dS/da = dS/db = 0
%   được hệ phương trình chuẩn:
%       n.a        + (sum X).b   = sum Y
%       (sum X).a  + (sum X^2).b = sum X.Y
%   Giải bằng công thức Cramer:
%       b = (n.sum XY - sum X.sum Y) / (n.sum X^2 - (sum X)^2)
%       a = (sum Y - b.sum X) / n
%
%   Hàm này là lõi chung cho các mô hình hồi quy (tuyến tính và các mô hình
%   đưa được về dạng tuyến tính bằng phép đổi biến).

X = X(:);
Y = Y(:);
n = numel(X);
if n < 2 || numel(Y) ~= n
    error('BinhPhuongToiThieu:kichThuoc', 'Cần ít nhất 2 cặp dữ liệu và số giá trị x, y phải bằng nhau.');
end
if any(~isfinite(X)) || any(~isfinite(Y))
    error('BinhPhuongToiThieu:giaTri', 'Dữ liệu phải là các số hữu hạn.');
end

Sx = sum(X);
Sy = sum(Y);
Sxx = sum(X.^2);
Sxy = sum(X .* Y);
D = n * Sxx - Sx^2;
if abs(D) <= 1e-12 * max(1, n * Sxx)
    error('BinhPhuongToiThieu:suyBien', ...
        'Các giá trị x (sau khi đổi biến) trùng nhau nên không xác định được đường hồi quy.');
end
b = (n * Sxy - Sx * Sy) / D;
a = (Sy - b * Sx) / n;
end
