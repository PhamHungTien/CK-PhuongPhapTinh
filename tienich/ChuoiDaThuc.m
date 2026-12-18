function s = ChuoiDaThuc(P, ten)
%CHUOIDATHUC  Đổi vector hệ số đa thức (lũy thừa giảm dần) thành chuỗi dễ đọc.
%
%   s = ChuoiDaThuc([2 0 -1 4])           % 'P(x) = 2*x^3 - x + 4'
%   s = ChuoiDaThuc([2 0 -1 4], 'L0(x)')

if nargin < 2
    ten = 'P(x)';
end
P = P(:).';
bac = numel(P) - 1;
nguong = 1e-12 * max(1, max(abs(P)));
s = '';
for k = 1:numel(P)
    c = P(k);
    p = bac - k + 1;
    if abs(c) <= nguong
        continue
    end
    if p == 0
        phan = ChuoiSo(abs(c), 8);
    else
        if abs(abs(c) - 1) <= nguong
            heSo = '';
        else
            heSo = [ChuoiSo(abs(c), 8) '*'];
        end
        if p == 1
            phan = [heSo 'x'];
        else
            phan = sprintf('%sx^%d', heSo, p);
        end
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
s = [ten ' = ' s];
end
