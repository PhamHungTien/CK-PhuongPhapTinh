function v = GiaTriHam(f, t)
%GIATRIHAM  Tính f tại mọi phần tử của t (dùng khi vẽ đồ thị).
%   Các giá trị phức hoặc không xác định được thay bằng NaN để không vẽ.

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
v(imag(v) ~= 0 | ~isfinite(v)) = NaN;
v = real(v);
end
