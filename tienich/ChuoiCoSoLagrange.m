function dong = ChuoiCoSoLagrange(x)
%CHUOICOSOLAGRANGE  Các dòng mô tả đa thức cơ sở Lagrange L_i(x).
%
%   dong = ChuoiCoSoLagrange([0 1 2])
%   dong{1} = 'L0(x) = (x - 1)(x - 2) / [(0 - 1)(0 - 2)]'

n = numel(x);
dong = cell(n, 1);
for i = 1:n
    tu = '';
    mau = '';
    for j = [1:i - 1, i + 1:n]
        tu = [tu ChuoiNhanTu(x(j))]; %#ok<AGROW>
        mau = [mau '(' ChuoiSo(x(i), 8) ' - ' ChuoiSo(x(j), 8) ')']; %#ok<AGROW>
    end
    if isempty(tu)
        dong{i} = sprintf('L%d(x) = 1', i - 1);
    else
        dong{i} = sprintf('L%d(x) = %s / [%s]', i - 1, tu, mau);
    end
end
end
