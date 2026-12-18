function [a, b, R2, ham] = HoiQuyTuyenTinh(x, y)
%HOIQUYTUYENTINH  Hồi quy tuyến tính y = a + b.x (bình phương tối thiểu).
%
%   [a, b, R2, ham] = HoiQuyTuyenTinh(x, y)
%
%   Đầu ra
%     a, b : hệ số của đường thẳng hồi quy y = a + b.x
%     R2   : hệ số xác định R^2
%     ham  : function handle của phương trình hồi quy (để dự đoán, vẽ đồ thị)
%
%   Ví dụ
%     [a, b, R2] = HoiQuyTuyenTinh(1:9, [1 1.5 2 3 4 5 8 10 13])

x = x(:);
y = y(:);
[a, b] = BinhPhuongToiThieu(x, y);
ham = @(t) a + b * t;
R2 = HeSoXacDinh(y, ham(x));
end
