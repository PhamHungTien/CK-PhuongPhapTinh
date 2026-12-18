function [d, congThuc, diem] = DaoHamHamSo(f, x0, h, phuongPhap, bac)
%DAOHAMHAMSO  Xấp xỉ đạo hàm f'(x0) của hàm số bằng sai phân hữu hạn.
%
%   [d, congThuc, diem] = DaoHamHamSo(f, x0, h, phuongPhap, bac)
%
%   Đầu vào
%     f          : hàm số f(x) (function handle)
%     x0         : điểm cần tính đạo hàm
%     h          : bước h > 0
%     phuongPhap : 'tien' | 'lui' | 'trungtam'
%                  (chấp nhận cả 'Xấp xỉ tiến', 'Xấp xỉ lùi', 'Xấp xỉ trung tâm')
%     bac        : bậc sai số: 1 -> O(h), 2 -> O(h^2), 4 -> O(h^4)
%                  (chấp nhận cả chuỗi 'O(h)', 'O(h^2)', 'O(h^4)')
%
%   Đầu ra
%     d        : giá trị xấp xỉ f'(x0)
%     congThuc : công thức đã dùng (chuỗi)
%     diem     : các điểm x đã dùng để tính
%
%   Công thức
%     Tiến       O(h)  : [f(x+h) - f(x)] / h
%     Tiến       O(h^2): [-f(x+2h) + 4f(x+h) - 3f(x)] / (2h)
%     Lùi        O(h)  : [f(x) - f(x-h)] / h
%     Lùi        O(h^2): [3f(x) - 4f(x-h) + f(x-2h)] / (2h)
%     Trung tâm  O(h^2): [f(x+h) - f(x-h)] / (2h)
%     Trung tâm  O(h^4): [-f(x+2h) + 8f(x+h) - 8f(x-h) + f(x-2h)] / (12h)
%
%   Ví dụ
%     d = DaoHamHamSo(@exp, 1, 0.1, 'trungtam', 2)

if ~(isscalar(x0) && isfinite(x0))
    error('DaoHamHamSo:x0', 'Điểm x0 phải là một số.');
end
if ~(isscalar(h) && isfinite(h) && h > 0)
    error('DaoHamHamSo:h', 'Bước h phải là một số dương.');
end
pp = chuanHoaPhuongPhap(phuongPhap);
k = chuanHoaBac(bac);

switch pp
    case 'tien'
        if k == 1
            diem = [x0, x0 + h];
            d = (f(x0 + h) - f(x0)) / h;
            congThuc = '[f(x0+h) - f(x0)] / h';
        elseif k == 2
            diem = [x0, x0 + h, x0 + 2*h];
            d = (-f(x0 + 2*h) + 4*f(x0 + h) - 3*f(x0)) / (2*h);
            congThuc = '[-f(x0+2h) + 4f(x0+h) - 3f(x0)] / (2h)';
        else
            error('DaoHamHamSo:bac', 'Xấp xỉ tiến chỉ có bậc O(h) hoặc O(h^2).');
        end
    case 'lui'
        if k == 1
            diem = [x0 - h, x0];
            d = (f(x0) - f(x0 - h)) / h;
            congThuc = '[f(x0) - f(x0-h)] / h';
        elseif k == 2
            diem = [x0 - 2*h, x0 - h, x0];
            d = (3*f(x0) - 4*f(x0 - h) + f(x0 - 2*h)) / (2*h);
            congThuc = '[3f(x0) - 4f(x0-h) + f(x0-2h)] / (2h)';
        else
            error('DaoHamHamSo:bac', 'Xấp xỉ lùi chỉ có bậc O(h) hoặc O(h^2).');
        end
    case 'trungtam'
        if k == 2
            diem = [x0 - h, x0 + h];
            d = (f(x0 + h) - f(x0 - h)) / (2*h);
            congThuc = '[f(x0+h) - f(x0-h)] / (2h)';
        elseif k == 4
            diem = [x0 - 2*h, x0 - h, x0 + h, x0 + 2*h];
            d = (-f(x0 + 2*h) + 8*f(x0 + h) - 8*f(x0 - h) + f(x0 - 2*h)) / (12*h);
            congThuc = '[-f(x0+2h) + 8f(x0+h) - 8f(x0-h) + f(x0-2h)] / (12h)';
        else
            error('DaoHamHamSo:bac', 'Xấp xỉ trung tâm có bậc O(h^2) hoặc O(h^4).');
        end
end
if ~(isreal(d) && isfinite(d))
    error('DaoHamHamSo:giaTri', 'Không tính được f tại các điểm %s.', mat2str(diem, 6));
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
    error('DaoHamHamSo:phuongPhap', 'Phương pháp "%s" không hợp lệ (tiến, lùi hoặc trung tâm).', s);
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
