function s = ChuoiNhanTu(xk)
%CHUOINHANTU  Chuỗi của nhân tử (x - x_k), VD ChuoiNhanTu(2) -> '(x - 2)'.

if xk == 0
    s = 'x';
elseif xk > 0
    s = ['(x - ' ChuoiSo(xk, 8) ')'];
else
    s = ['(x + ' ChuoiSo(-xk, 8) ')'];
end
end
