function [xn, yn] = LayMauTichPhan(varargin)
%LAYMAUTICHPHAN  Chuẩn bị các mốc (x_i, y_i) cho các công thức tích phân.
%
%   [xn, yn] = LayMauTichPhan(x, y)        % từ bảng dữ liệu
%   [xn, yn] = LayMauTichPhan(f, a, b, N)  % từ hàm số: chia [a, b] thành N đoạn
%
%   Với hàm số: h = (b - a)/N, x_i = a + i.h, y_i = f(x_i), i = 0..N.
%   Với bảng dữ liệu: các x_i phải tăng dần.

if nargin >= 1 && isa(varargin{1}, 'function_handle')
    if nargin < 4
        error('LayMauTichPhan:thieuDoiSo', 'Cần nhập f, a, b và N.');
    end
    f = varargin{1};
    a = varargin{2};
    b = varargin{3};
    N = varargin{4};
    if ~(isscalar(a) && isscalar(b) && isfinite(a) && isfinite(b) && a ~= b)
        error('LayMauTichPhan:can', 'Cận tích phân a, b phải là hai số khác nhau.');
    end
    if ~(isscalar(N) && N >= 1 && N == round(N))
        error('LayMauTichPhan:N', 'Số đoạn chia N phải là số nguyên dương.');
    end
    xn = linspace(a, b, N + 1);
    try
        yn = f(xn);
        if ~isequal(size(yn), size(xn))
            if isscalar(yn)
                yn = yn + zeros(size(xn));
            else
                yn = arrayfun(f, xn);
            end
        end
    catch
        yn = arrayfun(f, xn);
    end
else
    if nargin < 2
        error('LayMauTichPhan:thieuDoiSo', 'Cần nhập dữ liệu x và y.');
    end
    xn = varargin{1}(:).';
    yn = varargin{2}(:).';
    if numel(xn) < 2 || numel(xn) ~= numel(yn)
        error('LayMauTichPhan:kichThuoc', 'Cần ít nhất 2 mốc và số giá trị x, y phải bằng nhau.');
    end
    if any(diff(xn) <= 0)
        error('LayMauTichPhan:tangDan', 'Các giá trị x phải tăng dần và khác nhau.');
    end
end
if any(~isfinite(xn)) || any(~isfinite(yn)) || ~isreal(yn)
    error('LayMauTichPhan:giaTri', 'Hàm số hoặc dữ liệu không xác định tại một số mốc.');
end
end
