function kq = KiemThu()
%KIEMTHU  Kiểm thử các hàm phương pháp và so sánh với hàm có sẵn của MATLAB.
%
%   kq = KiemThu()
%
%   Mỗi phép thử ghi lại: nhóm, phương pháp, dữ liệu, kết quả, giá trị tham
%   chiếu, sai số và Đạt/Không đạt. Kết quả được in ra Command Window và lưu
%   vào kiemthu/ket_qua/kiem_thu.txt, kiem_thu.json.
%   Giá trị tham chiếu: fzero, polyfit/polyval, integral, trapz, gradient và
%   các giá trị giải tích (đạo hàm, tích phân đúng).

thuMuc = fileparts(mfilename('fullpath'));
goc = fileparts(thuMuc);
addpath(fullfile(goc, 'ham'), fullfile(goc, 'tienich'));
thuMucRa = fullfile(thuMuc, 'ket_qua');
if ~exist(thuMucRa, 'dir')
    mkdir(thuMucRa);
end

kq = struct('nhom', {}, 'phuongPhap', {}, 'duLieu', {}, 'ketQua', {}, ...
    'thamChieu', {}, 'saiSo', {}, 'nguong', {}, 'dat', {}, 'ghiChu', {});

% ======================= 1. Tìm nghiệm =======================
pt = {
    'x^3 - x - 1',       @(x) x.^3 - x - 1,      @(x) 3*x.^2 - 1,     @(x) 6*x,      1, 2, @(x) (x + 1).^(1/3), '(x+1)^(1/3)'
    'x - sin(x) - 0.25', @(x) x - sin(x) - 0.25, @(x) 1 - cos(x),     @(x) sin(x),   1, 2, @(x) sin(x) + 0.25,  'sin(x) + 0.25'
    'exp(-x) - x',       @(x) exp(-x) - x,       @(x) -exp(-x) - 1,   @(x) exp(-x),  0.5, 1, @(x) exp(-x),      'exp(-x)'
    };
saiSo = 1e-6;
tuyChon = optimset('TolX', 1e-15);
for k = 1:size(pt, 1)
    [ten, f, df, d2f, a, b, phi, tenPhi] = pt{k, :};
    xThat = fzero(f, [a, b], tuyChon);
    moTa = sprintf('f(x) = %s, [%g, %g], eps = %g', ten, a, b, saiSo);
    [x, n] = ChiaDoi(f, a, b, saiSo);
    kq = them(kq, 'Nghiệm', 'Chia đôi', moTa, x, xThat, saiSo, sprintf('n = %d', n));
    [x, n, ~, q] = Lap(phi, a, b, saiSo);
    kq = them(kq, 'Nghiệm', 'Lặp', [moTa ', phi = ' tenPhi], x, xThat, saiSo, ...
        sprintf('n = %d, q = %.3g', n, q));
    [x, n, ~, x0] = TiepTuyen(f, df, d2f, a, b, saiSo);
    kq = them(kq, 'Nghiệm', 'Newton', moTa, x, xThat, saiSo, sprintf('n = %d, x0 = %g', n, x0));
end
% Hàm lặp tự tạo phi(x) = x - f(x)/M
f = pt{1, 2};
[phi, moTaPhi] = TaoHamLap(f, pt{1, 3}, 1, 2, pt{1, 1});
[x, n, ~, q] = Lap(phi, 1, 2, saiSo);
kq = them(kq, 'Nghiệm', 'Lặp (phi tự tạo)', ['phi(x) = ' moTaPhi], x, fzero(f, [1, 2], tuyChon), ...
    saiSo, sprintf('n = %d, q = %.3g', n, q));
% Trường hợp lỗi: f(a), f(b) cùng dấu phải bị từ chối
kq = thuLoi(kq, 'Nghiệm', 'Chia đôi', 'f(x) = x^2 + 1 trên [-1, 1] (không đổi dấu)', ...
    @() ChiaDoi(@(x) x.^2 + 1, -1, 1, 1e-3));

% ======================= 2. Nội suy =======================
bo = {
    [0 1 2 3],          [1 3 11 31],              1.5,  'y = x^3 + x + 1'
    [0.1 0.2 0.3 0.4],  sin([0.1 0.2 0.3 0.4]),   0.14, 'y = sin(x)'
    [1 2 4 5 7],        log([1 2 4 5 7]),         3,    'y = ln(x), mốc không cách đều'
    };
for k = 1:size(bo, 1)
    [x, y, xq, ten] = bo{k, :};
    Pref = polyfit(x, y, numel(x) - 1);
    yRef = polyval(Pref, xq);
    moTa = sprintf('%s, x = %s, x* = %g', ten, mat2str(x), xq);
    [yq, P] = NoiSuyNewton(x, y, xq);
    kq = them(kq, 'Nội suy', 'Newton - giá trị P(x*)', moTa, yq, yRef, 1e-9, 'so với polyfit + polyval');
    kq = them(kq, 'Nội suy', 'Newton - hệ số đa thức', moTa, max(abs(P - Pref)), 0, 1e-8, ...
        'max |hệ số - hệ số polyfit|');
    [yq, P] = NoiSuyLagrange(x, y, xq);
    kq = them(kq, 'Nội suy', 'Lagrange - giá trị P(x*)', moTa, yq, yRef, 1e-9, 'so với polyfit + polyval');
    kq = them(kq, 'Nội suy', 'Lagrange - hệ số đa thức', moTa, max(abs(P - Pref)), 0, 1e-8, ...
        'max |hệ số - hệ số polyfit|');
end
kq = thuLoi(kq, 'Nội suy', 'Newton', 'hai mốc trùng nhau x = [1 1 2]', ...
    @() NoiSuyNewton([1 1 2], [1 2 3], 1.5));

% ======================= 3. Hồi quy =======================
x1 = 1:9;
y1 = [1 1.5 2 3 4 5 8 10 13];
x2 = [2.5 3.5 5 6 7.5 10 12.5 15 17.5 20];
y2 = [13 11 8.5 8.2 7 6.2 5.2 4.8 4.6 4.3];
mh = {
    'Tuyến tính y = a + b*x', @HoiQuyTuyenTinh, x1, y1, @(x, y) polyfit(x, y, 1),          @(c) [c(2), c(1)]
    'Hàm mũ y = a*b^x',       @HoiQuyHamMu,     x1, y1, @(x, y) polyfit(x, log(y), 1),     @(c) [exp(c(2)), exp(c(1))]
    'Mũ e y = a*e^(b*x)',     @HoiQuyMuE,       x1, y1, @(x, y) polyfit(x, log(y), 1),     @(c) [exp(c(2)), c(1)]
    'Lũy thừa y = a*x^b',     @HoiQuyLuyThua,   x2, y2, @(x, y) polyfit(log(x), log(y), 1), @(c) [exp(c(2)), c(1)]
    'Logarit y = a + b*ln(x)', @HoiQuyLogarit,  x2, y2, @(x, y) polyfit(log(x), y, 1),     @(c) [c(2), c(1)]
    };
for k = 1:size(mh, 1)
    [ten, ham, x, y, thamChieu, doiHeSo] = mh{k, :};
    [a, b, R2] = ham(x, y);
    ab = doiHeSo(thamChieu(x, y));
    moTa = sprintf('x = %s, y = %s', mat2str(x), mat2str(y));
    kq = them(kq, 'Hồi quy', [ten ' - hệ số a'], moTa, a, ab(1), 1e-9 * max(1, abs(ab(1))), ...
        sprintf('R^2 = %.6f; tham chiếu polyfit', R2));
    kq = them(kq, 'Hồi quy', [ten ' - hệ số b'], moTa, b, ab(2), 1e-9 * max(1, abs(ab(2))), ...
        'tham chiếu polyfit');
end
[~, ~, R2] = HoiQuyTuyenTinh(x1, y1);
r = corrcoef(x1, y1);
kq = them(kq, 'Hồi quy', 'Tuyến tính - R^2', 'dữ liệu x1, y1', R2, r(1, 2)^2, 1e-12, ...
    'R^2 = bình phương hệ số tương quan (corrcoef)');
kq = thuLoi(kq, 'Hồi quy', 'Mũ e', 'có y <= 0 (không lấy được ln y)', ...
    @() HoiQuyMuE([1 2 3], [1 -2 3]));

% ======================= 4. Đạo hàm =======================
f = @(x) exp(x);
x0 = 1;
dung = exp(1);
ct = {'Xấp xỉ tiến', 'tien', 1; 'Xấp xỉ tiến', 'tien', 2; 'Xấp xỉ lùi', 'lui', 1; ...
      'Xấp xỉ lùi', 'lui', 2; 'Xấp xỉ trung tâm', 'trungtam', 2; 'Xấp xỉ trung tâm', 'trungtam', 4};
cacH = [0.1 0.05 0.025];
for k = 1:size(ct, 1)
    loi = zeros(size(cacH));
    for j = 1:numel(cacH)
        loi(j) = abs(DaoHamHamSo(f, x0, cacH(j), ct{k, 2}, ct{k, 3}) - dung);
    end
    bacQuanSat = log2(loi(1:end - 1) ./ loi(2:end));
    if ct{k, 3} == 1
        tenBac = 'O(h)';
    else
        tenBac = sprintf('O(h^%d)', ct{k, 3});
    end
    moTa = sprintf('f(x) = e^x, x0 = 1, h = %s, sai số = %s', mat2str(cacH), mat2str(loi, 3));
    kq = them(kq, 'Đạo hàm', [ct{k, 1} ' ' tenBac ' - bậc hội tụ'], moTa, ...
        mean(bacQuanSat), ct{k, 3}, 0.3, 'bậc quan sát = log2(e(h)/e(h/2))');
end
xd = 0:0.1:0.5;
yd = exp(xd);
dDL = DaoHamDuLieu(xd, yd, 0.2, 'trungtam', 2);
dHS = DaoHamHamSo(f, 0.2, 0.1, 'trungtam', 2);
kq = them(kq, 'Đạo hàm', 'Dữ liệu x, y - trung tâm O(h^2)', 'x = 0:0.1:0.5, y = e^x, x0 = 0.2', ...
    dDL, dHS, 1e-12, 'trùng với công thức từ hàm số cùng h = 0.1');
dTatCa = DaoHamDuLieu(xd, yd, [], 'trungtam', 2);
g = gradient(yd, 0.1);
kq = them(kq, 'Đạo hàm', 'Dữ liệu x, y - mọi mốc trong', 'x = 0:0.1:0.5, y = e^x', ...
    max(abs(dTatCa(2:end - 1) - g(2:end - 1))), 0, 1e-12, 'so với gradient của MATLAB');
kq = thuLoi(kq, 'Đạo hàm', 'Dữ liệu x, y - tiến', 'x0 là mốc cuối (không có mốc phía sau)', ...
    @() DaoHamDuLieu(xd, yd, 0.5, 'tien', 1));

% ======================= 5. Tích phân =======================
f = @(x) sin(x);
dung = 2;
cacN = [6 12 24];
% Cận sai số lý thuyết với f = sin(x): M2 = M4 = 1, b - a = pi, h = pi/6
h6 = pi / 6;
pp = {'Hình thang', @TichPhanHinhThang, 2, pi * h6^2 / 12, '(b-a)h^2 M2/12'; ...
      'Simpson 1/3', @TichPhanSimpson13, 4, pi * h6^4 / 180, '(b-a)h^4 M4/180'; ...
      'Simpson 3/8', @TichPhanSimpson38, 4, pi * h6^4 / 80, '(b-a)h^4 M4/80'};
for k = 1:size(pp, 1)
    loi = zeros(size(cacN));
    for j = 1:numel(cacN)
        loi(j) = abs(pp{k, 2}(f, 0, pi, cacN(j)) - dung);
    end
    I6 = pp{k, 2}(f, 0, pi, 6);
    kq = them(kq, 'Tích phân', [pp{k, 1} ' - so với integral'], 'sin(x) trên [0, pi], N = 6', ...
        I6, integral(f, 0, pi), pp{k, 4}, ['ngưỡng = cận sai số lý thuyết ' pp{k, 5}]);
    bacQuanSat = log2(loi(1:end - 1) ./ loi(2:end));
    kq = them(kq, 'Tích phân', [pp{k, 1} ' - bậc hội tụ'], ...
        sprintf('sin(x) trên [0, pi], N = %s, sai số = %s', mat2str(cacN), mat2str(loi, 3)), ...
        mean(bacQuanSat), pp{k, 3}, 0.3, 'bậc quan sát = log2(e(N)/e(2N))');
end
xt = 0:0.25:1.5;
yt = exp(xt);
kq = them(kq, 'Tích phân', 'Hình thang từ dữ liệu x, y', 'x = 0:0.25:1.5, y = e^x', ...
    TichPhanHinhThang(xt, yt), trapz(xt, yt), 1e-12, 'so với trapz của MATLAB');
xk = [0 0.2 0.5 0.6 1];
kq = them(kq, 'Tích phân', 'Hình thang - mốc không cách đều', sprintf('x = %s, y = x^2', mat2str(xk)), ...
    TichPhanHinhThang(xk, xk.^2), trapz(xk, xk.^2), 1e-12, 'so với trapz của MATLAB');
kq = them(kq, 'Tích phân', 'Simpson 1/3 từ dữ liệu x, y', 'x = 0:0.25:1.5, y = e^x', ...
    TichPhanSimpson13(xt, yt), TichPhanSimpson13(@exp, 0, 1.5, 6), 1e-12, 'trùng với cách nhập hàm số');
kq = them(kq, 'Tích phân', 'Hình thang (Lab 7)', 'x^3*sin(x) trên [0, 1], N = 10', ...
    TichPhanHinhThang(@(x) x.^3 .* sin(x), 0, 1, 10), 0.179651576891, 1e-11, 'đối chiếu kết quả Lab 7');
kq = thuLoi(kq, 'Tích phân', 'Simpson 1/3', 'N = 5 (lẻ)', @() TichPhanSimpson13(f, 0, pi, 5));
kq = thuLoi(kq, 'Tích phân', 'Simpson 3/8', 'N = 4 (không chia hết cho 3)', @() TichPhanSimpson38(f, 0, pi, 4));

% ======================= In và lưu kết quả =======================
soDat = sum([kq.dat]);
fid = fopen(fullfile(thuMucRa, 'kiem_thu.txt'), 'w', 'n', 'UTF-8');
dong = sprintf('KẾT QUẢ KIỂM THỬ: %d/%d phép thử đạt', soDat, numel(kq));
fprintf('%s\n', dong);
fprintf(fid, '%s\n', dong);
for k = 1:numel(kq)
    if kq(k).dat
        dau = 'ĐẠT';
    else
        dau = 'KHÔNG ĐẠT';
    end
    dong = sprintf('[%s] %s | %s | %s | kết quả = %.12g | tham chiếu = %.12g | sai số = %.3g (ngưỡng %.3g) | %s', ...
        dau, kq(k).nhom, kq(k).phuongPhap, kq(k).duLieu, kq(k).ketQua, kq(k).thamChieu, ...
        kq(k).saiSo, kq(k).nguong, kq(k).ghiChu);
    fprintf('%s\n', dong);
    fprintf(fid, '%s\n', dong);
end
fclose(fid);
fid = fopen(fullfile(thuMucRa, 'kiem_thu.json'), 'w', 'n', 'UTF-8');
fprintf(fid, '%s', jsonencode(kq));
fclose(fid);
end

% ----------------------------------------------------------------------
function kq = them(kq, nhom, phuongPhap, duLieu, ketQua, thamChieu, nguong, ghiChu)
saiSo = abs(ketQua - thamChieu);
k = numel(kq) + 1;
kq(k).nhom = nhom;
kq(k).phuongPhap = phuongPhap;
kq(k).duLieu = duLieu;
kq(k).ketQua = ketQua;
kq(k).thamChieu = thamChieu;
kq(k).saiSo = saiSo;
kq(k).nguong = nguong;
kq(k).dat = saiSo <= nguong;
kq(k).ghiChu = ghiChu;
end

function kq = thuLoi(kq, nhom, phuongPhap, duLieu, lenh)
% Phép thử đạt khi hàm báo lỗi đúng như mong đợi.
try
    lenh();
    biBao = false;
    thongBao = 'không báo lỗi';
catch loi
    biBao = true;
    thongBao = loi.message;
end
k = numel(kq) + 1;
kq(k).nhom = nhom;
kq(k).phuongPhap = [phuongPhap ' - dữ liệu sai'];
kq(k).duLieu = duLieu;
kq(k).ketQua = double(biBao);
kq(k).thamChieu = 1;
kq(k).saiSo = double(~biBao);
kq(k).nguong = 0;
kq(k).dat = biBao;
kq(k).ghiChu = ['Báo lỗi: ' thongBao];
end
