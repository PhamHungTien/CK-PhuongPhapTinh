function [yq, P, heSo, bangTSP] = NoiSuyNewton(x, y, xq)
%NOISUYNEWTON  Đa thức nội suy Newton (dùng tỷ sai phân).
%
%   [yq, P, heSo, bangTSP] = NoiSuyNewton(x, y, xq)
%   [~,  P, heSo, bangTSP] = NoiSuyNewton(x, y)
%
%   Đầu vào
%     x, y : các mốc nội suy x_0, ..., x_n (phân biệt) và giá trị y_i = f(x_i)
%     xq   : (tùy chọn) các điểm cần tính giá trị nội suy
%
%   Đầu ra
%     yq      : giá trị P_n(xq) ([] nếu không truyền xq)
%     P       : hệ số đa thức dạng chính tắc a_n x^n + ... + a_1 x + a_0,
%               xếp theo lũy thừa giảm dần (dùng được với polyval)
%     heSo    : hệ số Newton [f[x0], f[x0,x1], ..., f[x0,...,xn]]
%     bangTSP : bảng tỷ sai phân, cột j là tỷ sai phân cấp j-1
%
%   Công thức
%     f[x_i, ..., x_(i+k)] = (f[x_(i+1), ..., x_(i+k)] - f[x_i, ..., x_(i+k-1)])
%                            / (x_(i+k) - x_i)
%     P_n(x) = f[x0] + f[x0,x1](x - x0) + f[x0,x1,x2](x - x0)(x - x1) + ...
%              + f[x0,...,xn](x - x0)(x - x1)...(x - x_(n-1))
%     Giá trị P_n(x) được tính bằng sơ đồ Horner dạng Newton.
%
%   Ví dụ
%     [p, P] = NoiSuyNewton([0 1 2 3], [1 3 11 31], 1.5)

x = x(:).';
y = y(:).';
n = numel(x);
if n < 2 || numel(y) ~= n
    error('NoiSuyNewton:kichThuoc', 'Cần ít nhất 2 mốc và số giá trị x, y phải bằng nhau.');
end
if any(~isfinite(x)) || any(~isfinite(y))
    error('NoiSuyNewton:giaTri', 'Dữ liệu x, y phải là các số hữu hạn.');
end
if numel(unique(x)) < n
    error('NoiSuyNewton:trungMoc', 'Các mốc nội suy x_i phải khác nhau.');
end

% Bảng tỷ sai phân
bangTSP = NaN(n, n);
bangTSP(:, 1) = y(:);
for j = 2:n
    for i = 1:n - j + 1
        bangTSP(i, j) = (bangTSP(i + 1, j - 1) - bangTSP(i, j - 1)) / (x(i + j - 1) - x(i));
    end
end
heSo = bangTSP(1, :);

% Khai triển về dạng chính tắc: P = c_n; P = P.(x - x_k) + c_k
P = heSo(n);
for k = n - 1:-1:1
    P = conv(P, [1, -x(k)]);
    P(end) = P(end) + heSo(k);
end

% Giá trị nội suy tại xq (sơ đồ Horner dạng Newton)
if nargin >= 3 && ~isempty(xq)
    yq = heSo(n) * ones(size(xq));
    for k = n - 1:-1:1
        yq = yq .* (xq - x(k)) + heSo(k);
    end
else
    yq = [];
end
end
