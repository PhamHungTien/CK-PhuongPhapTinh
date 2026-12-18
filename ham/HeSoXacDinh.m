function R2 = HeSoXacDinh(y, yMoHinh)
%HESOXACDINH  Hệ số xác định R^2 của mô hình hồi quy.
%
%   R2 = HeSoXacDinh(y, yMoHinh)
%
%   R^2 = 1 - S_r / S_t, với
%     S_r = sum (y_i - yMoHinh_i)^2   (tổng bình phương sai số của mô hình)
%     S_t = sum (y_i - trung bình y)^2 (tổng bình phương độ lệch của dữ liệu)
%   R^2 càng gần 1 thì mô hình càng khớp dữ liệu. Nếu S_t = 0 thì trả NaN.

y = y(:);
yMoHinh = yMoHinh(:);
Sr = sum((y - yMoHinh).^2);
St = sum((y - mean(y)).^2);
if St == 0
    R2 = NaN;
else
    R2 = 1 - Sr / St;
end
end
