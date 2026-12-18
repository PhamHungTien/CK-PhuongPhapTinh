function s = ChuoiDangNewton(heSo, x)
%CHUOIDANGNEWTON  Chuỗi đa thức nội suy viết theo dạng Newton.
%
%   s = ChuoiDangNewton(heSo, x)
%   VD heSo = [1 2 3 1], x = [0 1 2 3]:
%   'P(x) = 1 + 2*x + 3*x(x - 1) + x(x - 1)(x - 2)'

s = '';
tich = '';
for k = 1:numel(heSo)
    c = heSo(k);
    if k > 1
        tich = [tich ChuoiNhanTu(x(k - 1))]; %#ok<AGROW>
    end
    if abs(c) <= 1e-12 * max(1, max(abs(heSo)))
        continue
    end
    if k == 1
        phan = ChuoiSo(abs(c), 8);
    elseif abs(abs(c) - 1) <= 1e-12
        phan = tich;
    else
        phan = [ChuoiSo(abs(c), 8) '*' tich];
    end
    if isempty(s)
        if c < 0
            s = ['-' phan];
        else
            s = phan;
        end
    elseif c < 0
        s = [s ' - ' phan]; %#ok<AGROW>
    else
        s = [s ' + ' phan]; %#ok<AGROW>
    end
end
if isempty(s)
    s = '0';
end
s = ['P(x) = ' s];
end
