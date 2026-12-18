function [a, b, R2, ham] = HoiQuyLogarit(x, y)
%HOIQUYLOGARIT  Hồi quy logarit y = a + b.ln x.
%
%   [a, b, R2, ham] = HoiQuyLogarit(x, y)
%
%   Đặt X = ln x (cần x > 0) rồi hồi quy tuyến tính y = a + b.X.
%
%   Đầu ra
%     a, b : hệ số của y = a + b.ln x
%     R2   : hệ số xác định R^2
%     ham  : function handle của phương trình hồi quy

x = x(:);
y = y(:);
if any(x <= 0)
    error('HoiQuyLogarit:xAm', 'Hồi quy logarit y = a + b.ln x cần mọi x > 0.');
end
[a, b] = BinhPhuongToiThieu(log(x), y);
ham = @(t) a + b * log(t);
R2 = HeSoXacDinh(y, ham(x));
end
