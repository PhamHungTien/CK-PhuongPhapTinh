function [a, b, R2, ham] = HoiQuyHamMu(x, y)
%HOIQUYHAMMU  Hồi quy hàm mũ y = a.b^x.
%
%   [a, b, R2, ham] = HoiQuyHamMu(x, y)
%
%   Tuyến tính hóa (cần y > 0):
%       ln y = ln a + x.ln b.
%   Đặt Y = ln y, A = ln a, B = ln b rồi hồi quy tuyến tính Y = A + B.x,
%   suy ra a = e^A, b = e^B.
%
%   Đầu ra
%     a, b : hệ số của y = a.b^x
%     R2   : hệ số xác định R^2 (tính trên thang y ban đầu)
%     ham  : function handle của phương trình hồi quy

x = x(:);
y = y(:);
if any(y <= 0)
    error('HoiQuyHamMu:yAm', 'Hồi quy hàm mũ y = a.b^x cần mọi y > 0 (phải lấy ln y).');
end
[A, B] = BinhPhuongToiThieu(x, log(y));
a = exp(A);
b = exp(B);
ham = @(t) a * b .^ t;
R2 = HeSoXacDinh(y, ham(x));
end
