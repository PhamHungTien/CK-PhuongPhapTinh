function [yq, P, L] = NoiSuyLagrange(x, y, xq)
%NOISUYLAGRANGE  Đa thức nội suy Lagrange.
%
%   [yq, P, L] = NoiSuyLagrange(x, y, xq)
%   [~,  P, L] = NoiSuyLagrange(x, y)
%
%   Đầu vào
%     x, y : các mốc nội suy x_0, ..., x_n (phân biệt) và giá trị y_i = f(x_i)
%     xq   : (tùy chọn) các điểm cần tính giá trị nội suy
%
%   Đầu ra
%     yq : giá trị P_n(xq) ([] nếu không truyền xq)
%     P  : hệ số đa thức dạng chính tắc (lũy thừa giảm dần, dùng với polyval)
%     L  : ma trận (n+1) x (n+1), hàng i là hệ số của đa thức cơ sở L_i(x)
%
%   Công thức
%     L_i(x) = prod_{j ~= i} (x - x_j) / (x_i - x_j)
%     P_n(x) = y_0 L_0(x) + y_1 L_1(x) + ... + y_n L_n(x)
%
%   Ví dụ
%     [p, P] = NoiSuyLagrange([0 1 2 3], [1 3 11 31], 1.5)

x = x(:).';
y = y(:).';
n = numel(x);
if n < 2 || numel(y) ~= n
    error('NoiSuyLagrange:kichThuoc', 'Cần ít nhất 2 mốc và số giá trị x, y phải bằng nhau.');
end
if any(~isfinite(x)) || any(~isfinite(y))
    error('NoiSuyLagrange:giaTri', 'Dữ liệu x, y phải là các số hữu hạn.');
end
if numel(unique(x)) < n
    error('NoiSuyLagrange:trungMoc', 'Các mốc nội suy x_i phải khác nhau.');
end

% Hệ số các đa thức cơ sở L_i(x)
L = zeros(n, n);
for i = 1:n
    tu = 1;
    mau = 1;
    for j = [1:i - 1, i + 1:n]
        tu = conv(tu, [1, -x(j)]);
        mau = mau * (x(i) - x(j));
    end
    L(i, :) = tu / mau;
end
P = y * L;

% Giá trị nội suy tại xq theo đúng công thức Lagrange
if nargin >= 3 && ~isempty(xq)
    yq = zeros(size(xq));
    for i = 1:n
        Li = ones(size(xq));
        for j = [1:i - 1, i + 1:n]
            Li = Li .* (xq - x(j)) / (x(i) - x(j));
        end
        yq = yq + y(i) * Li;
    end
else
    yq = [];
end
end
