function C = BangChuoi(A, soChuSo)
%BANGCHUOI  Đổi ma trận số thành cell chuỗi để hiển thị trong bảng (uitable).
%   Ô NaN được để trống.

if nargin < 2
    soChuSo = 10;
end
C = cell(size(A));
for k = 1:numel(A)
    if isnan(A(k))
        C{k} = '';
    else
        C{k} = ChuoiSo(A(k), soChuSo);
    end
end
end
