function [a, b, R2, ham] = HoiQuyLuyThua(x, y)
%HOIQUYLUYTHUA  Hồi quy lũy thừa y = a.x^b.
%
%   [a, b, R2, ham] = HoiQuyLuyThua(x, y)
%
%   Tuyến tính hóa (cần x > 0 và y > 0):
%       ln y = ln a + b.ln x.
%   Đặt X = ln x, Y = ln y, A = ln a rồi hồi quy tuyến tính Y = A + b.X,
%   suy ra a = e^A.
%
%   Đầu ra
%     a, b : hệ số của y = a.x^b
%     R2   : hệ số xác định R^2 (tính trên thang y ban đầu)
%     ham  : function handle của phương trình hồi quy

x = x(:);
y = y(:);
if any(x <= 0) || any(y <= 0)
    error('HoiQuyLuyThua:am', 'Hồi quy lũy thừa y = a.x^b cần mọi x > 0 và y > 0.');
end
[A, b] = BinhPhuongToiThieu(log(x), log(y));
a = exp(A);
ham = @(t) a * t .^ b;
R2 = HeSoXacDinh(y, ham(x));
end
