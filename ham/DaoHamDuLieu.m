function [d, congThuc, chiSo] = DaoHamDuLieu(x, y, x0, phuongPhap, bac)
%DAOHAMDULIEU  Xấp xỉ đạo hàm từ bảng dữ liệu (x_i, y_i).
%
%   [d, congThuc, chiSo] = DaoHamDuLieu(x, y, x0, phuongPhap, bac)
%   d = DaoHamDuLieu(x, y, [], phuongPhap, bac)   % tính tại mọi mốc
%
%   Đầu vào
%     x, y       : bảng dữ liệu, các x_i khác nhau
%     x0         : mốc cần tính đạo hàm (phải trùng một x_i).
%                  Để trống [] để tính tại mọi mốc (NaN ở mốc không đủ điểm).
%     phuongPhap : 'tien' | 'lui' | 'trungtam' (hoặc 'Xấp xỉ tiến', ...)
%     bac        : 1 -> O(h), 2 -> O(h^2), 4 -> O(h^4) (chỉ trung tâm)
%
%   Đầu ra
%     d        : giá trị đạo hàm xấp xỉ
%     congThuc : công thức đã dùng (khi tính tại một mốc)
%     chiSo    : chỉ số i của mốc x0 trong dữ liệu (sau khi sắp xếp x tăng dần)
%
%   Với dữ liệu cách đều bước h, các công thức giống hệt DaoHamHamSo:
%     Tiến  O(h)  : (y_(i+1) - y_i) / h
%     Tiến  O(h^2): (-y_(i+2) + 4y_(i+1) - 3y_i) / (2h)
%     Lùi   O(h)  : (y_i - y_(i-1)) / h
%     Lùi   O(h^2): (3y_i - 4y_(i-1) + y_(i-2)) / (2h)
%     Trung tâm O(h^2): (y_(i+1) - y_(i-1)) / (2h)
%     Trung tâm O(h^4): (-y_(i+2) + 8y_(i+1) - 8y_(i-1) + y_(i-2)) / (12h)
%   Với dữ liệu không cách đều: O(h) dùng tỷ sai phân, O(h^2) dùng đạo hàm
%   của đa thức nội suy bậc hai qua 3 mốc liên tiếp; O(h^4) cần cách đều.

x = x(:).';
y = y(:).';
n = numel(x);
if n < 2 || numel(y) ~= n
    error('DaoHamDuLieu:kichThuoc', 'Cần ít nhất 2 cặp dữ liệu và số giá trị x, y phải bằng nhau.');
end
if any(~isfinite(x)) || any(~isfinite(y))
    error('DaoHamDuLieu:giaTri', 'Dữ liệu x, y phải là các số hữu hạn.');
end
[x, thuTu] = sort(x);
y = y(thuTu);
if any(diff(x) == 0)
    error('DaoHamDuLieu:trungMoc', 'Các giá trị x phải khác nhau.');
end
pp = chuanHoaPhuongPhap(phuongPhap);
k = chuanHoaBac(bac);

if isempty(x0)
    d = NaN(1, n);
    for i = 1:n
        try
            d(i) = motMoc(x, y, i, pp, k);
        catch
            d(i) = NaN;
        end
    end
    congThuc = '';
    chiSo = 1:n;
    return
end

chiSo = find(abs(x - x0) <= 1e-9 * max(1, abs(x0)), 1);
if isempty(chiSo)
    error('DaoHamDuLieu:khongPhaiMoc', ...
        'x0 = %.6g không phải là một mốc trong dữ liệu x.', x0);
end
[d, congThuc] = motMoc(x, y, chiSo, pp, k);
end

function [d, ct] = motMoc(x, y, i, pp, k)
n = numel(x);
switch pp
    case 'tien'
        if k == 1
            canDu(i + 1 <= n, 'Xấp xỉ tiến O(h) cần mốc x_(i+1) phía sau x0.');
            h = x(i + 1) - x(i);
            d = (y(i + 1) - y(i)) / h;
            ct = sprintf('(y_(i+1) - y_i)/h, h = %.6g', h);
        elseif k == 2
            canDu(i + 2 <= n, 'Xấp xỉ tiến O(h^2) cần 2 mốc phía sau x0.');
            h1 = x(i + 1) - x(i);
            h2 = x(i + 2) - x(i + 1);
            d = -(2*h1 + h2) / (h1 * (h1 + h2)) * y(i) ...
                + (h1 + h2) / (h1 * h2) * y(i + 1) ...
                - h1 / (h2 * (h1 + h2)) * y(i + 2);
            ct = moTa('(-y_(i+2) + 4y_(i+1) - 3y_i)/(2h)', 'Tiến O(h^2)', h1, h2);
        else
            error('DaoHamDuLieu:bac', 'Xấp xỉ tiến chỉ có bậc O(h) hoặc O(h^2).');
        end
    case 'lui'
        if k == 1
            canDu(i - 1 >= 1, 'Xấp xỉ lùi O(h) cần mốc x_(i-1) phía trước x0.');
            h = x(i) - x(i - 1);
            d = (y(i) - y(i - 1)) / h;
            ct = sprintf('(y_i - y_(i-1))/h, h = %.6g', h);
        elseif k == 2
            canDu(i - 2 >= 1, 'Xấp xỉ lùi O(h^2) cần 2 mốc phía trước x0.');
            h1 = x(i) - x(i - 1);
            h2 = x(i - 1) - x(i - 2);
            d = (2*h1 + h2) / (h1 * (h1 + h2)) * y(i) ...
                - (h1 + h2) / (h1 * h2) * y(i - 1) ...
                + h1 / (h2 * (h1 + h2)) * y(i - 2);
            ct = moTa('(3y_i - 4y_(i-1) + y_(i-2))/(2h)', 'Lùi O(h^2)', h1, h2);
        else
            error('DaoHamDuLieu:bac', 'Xấp xỉ lùi chỉ có bậc O(h) hoặc O(h^2).');
        end
    case 'trungtam'
        if k == 2
            canDu(i - 1 >= 1 && i + 1 <= n, 'Xấp xỉ trung tâm O(h^2) cần mốc ở cả hai phía của x0.');
            h1 = x(i) - x(i - 1);
            h2 = x(i + 1) - x(i);
            d = -h2 / (h1 * (h1 + h2)) * y(i - 1) ...
                + (h2 - h1) / (h1 * h2) * y(i) ...
                + h1 / (h2 * (h1 + h2)) * y(i + 1);
            ct = moTa('(y_(i+1) - y_(i-1))/(2h)', 'Trung tâm O(h^2)', h1, h2);
        elseif k == 4
            canDu(i - 2 >= 1 && i + 2 <= n, 'Xấp xỉ trung tâm O(h^4) cần 2 mốc ở mỗi phía của x0.');
            buoc = diff(x(i - 2:i + 2));
            h = buoc(1);
            canDu(max(abs(buoc - h)) <= 1e-9 * max(1, abs(h)), ...
                'Xấp xỉ trung tâm O(h^4) cần 5 mốc cách đều quanh x0.');
            d = (-y(i + 2) + 8*y(i + 1) - 8*y(i - 1) + y(i - 2)) / (12*h);
            ct = sprintf('(-y_(i+2) + 8y_(i+1) - 8y_(i-1) + y_(i-2))/(12h), h = %.6g', h);
        else
            error('DaoHamDuLieu:bac', 'Xấp xỉ trung tâm có bậc O(h^2) hoặc O(h^4).');
        end
end
end

function canDu(dieuKien, thongBao)
if ~dieuKien
    error('DaoHamDuLieu:thieuMoc', '%s', thongBao);
end
end

function ct = moTa(congThucDeu, ten, h1, h2)
if abs(h1 - h2) <= 1e-9 * max(1, abs(h1))
    ct = sprintf('%s, h = %.6g', congThucDeu, h1);
else
    ct = sprintf(['%s (mốc không cách đều, h1 = %.6g, h2 = %.6g): ' ...
                  'đạo hàm đa thức nội suy bậc hai qua 3 mốc'], ten, h1, h2);
end
end

function pp = chuanHoaPhuongPhap(s)
s = lower(strtrim(char(s)));
if contains(s, 'tiến') || contains(s, 'tien') || strcmp(s, 'forward')
    pp = 'tien';
elseif contains(s, 'lùi') || contains(s, 'lui') || strcmp(s, 'backward')
    pp = 'lui';
elseif contains(s, 'trung') || strcmp(s, 'central')
    pp = 'trungtam';
else
    error('DaoHamDuLieu:phuongPhap', 'Phương pháp "%s" không hợp lệ (tiến, lùi hoặc trung tâm).', s);
end
end

function k = chuanHoaBac(b)
if isnumeric(b)
    k = b;
else
    s = char(b);
    if contains(s, '4') || contains(s, '⁴')
        k = 4;
    elseif contains(s, '2') || contains(s, '²')
        k = 2;
    else
        k = 1;
    end
end
end
