function s = ChuoiHoiQuy(moHinh, a, b)
%CHUOIHOIQUY  Chuỗi phương trình hồi quy với các hệ số đã tính.
%
%   s = ChuoiHoiQuy('tuyentinh', a, b)   % 'y = a + b*x'
%   moHinh: 'tuyentinh' | 'hammu' | 'mue' | 'luythua' | 'logarit'

sa = ChuoiSo(a, 10);
switch moHinh
    case 'tuyentinh'
        s = ['y = ' sa dauVaSo(b) '*x'];
    case 'hammu'
        s = ['y = ' sa '*(' ChuoiSo(b, 10) ')^x'];
    case 'mue'
        s = ['y = ' sa '*e^(' ChuoiSo(b, 10) '*x)'];
    case 'luythua'
        s = ['y = ' sa '*x^(' ChuoiSo(b, 10) ')'];
    case 'logarit'
        s = ['y = ' sa dauVaSo(b) '*ln(x)'];
    otherwise
        error('ChuoiHoiQuy:moHinh', 'Mô hình "%s" không hợp lệ.', moHinh);
end
end

function s = dauVaSo(v)
if v < 0
    s = [' - ' ChuoiSo(-v, 10)];
else
    s = [' + ' ChuoiSo(v, 10)];
end
end
