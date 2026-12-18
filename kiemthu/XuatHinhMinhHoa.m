function XuatHinhMinhHoa(thuMucRa)
%XUATHINHMINHHOA  Chạy UngDungPPT với các bộ dữ liệu mẫu và lưu ảnh từng tab.
%
%   XuatHinhMinhHoa              % lưu vào kiemthu/hinh
%   XuatHinhMinhHoa(thuMucRa)
%
%   Ảnh được chụp bằng exportapp, dùng để minh họa kết quả trong báo cáo.

thuMuc = fileparts(mfilename('fullpath'));
goc = fileparts(thuMuc);
if nargin < 1 || isempty(thuMucRa)
    thuMucRa = fullfile(thuMuc, 'hinh');
end
if ~exist(thuMucRa, 'dir')
    mkdir(thuMucRa);
end
addpath(goc);
app = UngDungPPT;
donDep = onCleanup(@() delete(app));
try
    theme(app.UIFigure, 'light');   % ảnh nền sáng cho báo cáo in (R2025a trở lên)
catch
end
pause(2);
tg = app.TabGroup;

% ---------------- Tab Nghiệm ----------------
tg.SelectedTab = app.NghiemTab;
app.NghiemFxEdit.Value = 'x^3 - x - 1';
app.NghiemAEdit.Value = '1';
app.NghiemBEdit.Value = '2';
app.NghiemSaiSoEdit.Value = '1e-4';
chon(app.NghiemPPDropDown, 'chiadoi');
bam(app.NghiemVeButton);
chup(app, thuMucRa, '01_nghiem_ve_do_thi');
bam(app.NghiemTimButton);
chup(app, thuMucRa, '02_nghiem_chia_doi');
chon(app.NghiemPPDropDown, 'lap');
app.NghiemPhiEdit.Value = '(x + 1)^(1/3)';
bam(app.NghiemTimButton);
chup(app, thuMucRa, '03_nghiem_lap');
app.NghiemPhiEdit.Value = '';
bam(app.NghiemTimButton);
chup(app, thuMucRa, '04_nghiem_lap_tu_tao');
chon(app.NghiemPPDropDown, 'newton');
bam(app.NghiemTimButton);
chup(app, thuMucRa, '05_nghiem_newton');

% ---------------- Tab Nội suy ----------------
tg.SelectedTab = app.NoiSuyTab;
app.NoiSuyXEdit.Value = '0 1 2 3';
app.NoiSuyYEdit.Value = '1 3 11 31';
app.NoiSuyXqEdit.Value = '1.5';
chon(app.NoiSuyPPDropDown, 'newton');
bam(app.NoiSuyDaThucButton);
bam(app.NoiSuyTinhButton);
chup(app, thuMucRa, '06_noisuy_newton');
chon(app.NoiSuyPPDropDown, 'lagrange');
bam(app.NoiSuyDaThucButton);
bam(app.NoiSuyTinhButton);
chup(app, thuMucRa, '07_noisuy_lagrange');

% ---------------- Tab Hồi quy ----------------
tg.SelectedTab = app.HoiQuyTab;
moHinh = {'tuyentinh', 'hammu', 'mue', 'luythua', 'logarit'};
tenFile = {'08_hoiquy_tuyen_tinh', '09_hoiquy_ham_mu', '10_hoiquy_mu_e', ...
    '11_hoiquy_luy_thua', '12_hoiquy_logarit'};
for k = 1:numel(moHinh)
    if k <= 3
        app.HoiQuyXEdit.Value = '1 2 3 4 5 6 7 8 9';
        app.HoiQuyYEdit.Value = '1 1.5 2 3 4 5 8 10 13';
        app.HoiQuyXqEdit.Value = '10';
    else
        app.HoiQuyXEdit.Value = '2.5 3.5 5 6 7.5 10 12.5 15 17.5 20';
        app.HoiQuyYEdit.Value = '13 11 8.5 8.2 7 6.2 5.2 4.8 4.6 4.3';
        app.HoiQuyXqEdit.Value = '9';
    end
    chon(app.HoiQuyPPDropDown, moHinh{k});
    bam(app.HoiQuyTimButton);
    bam(app.HoiQuyDuDoanButton);
    chup(app, thuMucRa, tenFile{k});
end

% ---------------- Tab Đạo hàm ----------------
tg.SelectedTab = app.DaoHamTab;
chon(app.DaoHamNguonDropDown, 'hamso');
app.DaoHamFxEdit.Value = 'exp(x)';
app.DaoHamHEdit.Value = '0.1';
app.DaoHamX0Edit.Value = '1';
chon(app.DaoHamPPDropDown, 'tien');
chon(app.DaoHamBacDropDown, 1);
bam(app.DaoHamTinhButton);
chup(app, thuMucRa, '13_daoham_ham_so_tien');
chon(app.DaoHamPPDropDown, 'lui');
chon(app.DaoHamBacDropDown, 2);
bam(app.DaoHamTinhButton);
chup(app, thuMucRa, '14_daoham_ham_so_lui');
chon(app.DaoHamPPDropDown, 'trungtam');
chon(app.DaoHamBacDropDown, 2);
bam(app.DaoHamTinhButton);
chup(app, thuMucRa, '15_daoham_ham_so_trung_tam');
chon(app.DaoHamNguonDropDown, 'dulieu');
app.DaoHamXEdit.Value = '0 0.1 0.2 0.3 0.4 0.5';
app.DaoHamYEdit.Value = '1 1.105171 1.221403 1.349859 1.491825 1.648721';
app.DaoHamX0Edit.Value = '0.2';
chon(app.DaoHamPPDropDown, 'trungtam');
chon(app.DaoHamBacDropDown, 2);
bam(app.DaoHamTinhButton);
chup(app, thuMucRa, '16_daoham_du_lieu');

% ---------------- Tab Tích phân ----------------
tg.SelectedTab = app.TichPhanTab;
chon(app.TichPhanNguonDropDown, 'dulieu');
app.TichPhanXEdit.Value = '0 0.25 0.5 0.75 1 1.25 1.5';
app.TichPhanYEdit.Value = '1 1.284025 1.648721 2.117000 2.718282 3.490343 4.481689';
chon(app.TichPhanPPDropDown, 'hinhthang');
bam(app.TichPhanTinhButton);
chup(app, thuMucRa, '17_tichphan_hinh_thang_du_lieu');
chon(app.TichPhanNguonDropDown, 'hamso');
app.TichPhanFxEdit.Value = 'sin(x)';
app.TichPhanAEdit.Value = '0';
app.TichPhanBEdit.Value = 'pi';
app.TichPhanNEdit.Value = 6;
ppTP = {'hinhthang', 'simpson13', 'simpson38'};
tenTP = {'18_tichphan_hinh_thang_ham_so', '19_tichphan_simpson13', '20_tichphan_simpson38'};
for k = 1:3
    chon(app.TichPhanPPDropDown, ppTP{k});
    bam(app.TichPhanTinhButton);
    chup(app, thuMucRa, tenTP{k});
end

% ---------------- Tab Giới thiệu nhóm ----------------
tg.SelectedTab = app.GioiThieuTab;
chup(app, thuMucRa, '21_gioi_thieu_nhom');

fprintf('Đã lưu ảnh vào %s\n', thuMucRa);
end

% ----------------------------------------------------------------------
function chon(dd, giaTri)
% Chọn một mục của DropDown và chạy callback ValueChangedFcn như khi bấm chuột.
dd.Value = giaTri;
if ~isempty(dd.ValueChangedFcn)
    dd.ValueChangedFcn(dd, []);
end
end

function bam(nut)
% Bấm nút: gọi callback ButtonPushedFcn.
nut.ButtonPushedFcn(nut, []);
end

function chup(app, thuMucRa, ten)
drawnow;
pause(1.5);
exportapp(app.UIFigure, fullfile(thuMucRa, [ten '.png']));
end
