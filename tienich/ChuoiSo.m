function s = ChuoiSo(v, soChuSo)
%CHUOISO  Đổi số thành chuỗi gọn để hiển thị (mặc định 10 chữ số có nghĩa).
%
%   s = ChuoiSo(1/3)      % '0.3333333333'
%   s = ChuoiSo(pi, 6)    % '3.14159'

if nargin < 2
    soChuSo = 10;
end
if isempty(v)
    s = '';
    return
end
if ~isscalar(v)
    phan = arrayfun(@(t) ChuoiSo(t, soChuSo), v, 'UniformOutput', false);
    s = strjoin(phan, '  ');
    return
end
if isnan(v)
    s = 'NaN';
    return
end
if abs(v) < 1e-14
    v = 0;
end
s = sprintf(['%.' num2str(soChuSo) 'g'], v);
end
