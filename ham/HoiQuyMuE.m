function [a, b, R2, ham] = HoiQuyMuE(x, y)
%HOIQUYMUE  Hồi quy mũ cơ số e: y = a.e^(b.x).
%
%   [a, b, R2, ham] = HoiQuyMuE(x, y)
%
%   Tuyến tính hóa (cần y > 0):
%       ln y = ln a + b.x.
%   Đặt Y = ln y, A = ln a rồi hồi quy tuyến tính Y = A + b.x, suy ra a = e^A.
%
%   Đầu ra
%     a, b : hệ số của y = a.e^(b.x)
%     R2   : hệ số xác định R^2 (tính trên thang y ban đầu)
%     ham  : function handle của phương trình hồi quy

x = x(:);
y = y(:);
if any(y <= 0)
    error('HoiQuyMuE:yAm', 'Hồi quy mũ e cần mọi y > 0 (phải lấy ln y).');
end
[A, b] = BinhPhuongToiThieu(x, log(y));
a = exp(A);
ham = @(t) a * exp(b * t);
R2 = HeSoXacDinh(y, ham(x));
end
