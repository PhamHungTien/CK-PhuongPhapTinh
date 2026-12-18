function hs = TaoHamSo(chuoi)
%TAOHAMSO  Chuyển biểu thức người dùng nhập (theo biến x) thành hàm số MATLAB.
%
%   hs = TaoHamSo('x^3 - x - 1')
%
%   Kết quả là struct gồm
%     hs.f        : function handle đã vector hóa, VD @(x) x.^3 - x - 1
%     hs.df       : đạo hàm f'(x)
%     hs.d2f      : đạo hàm f''(x)
%     hs.chuoi    : biểu thức đã chuẩn hóa (dạng hiển thị)
%     hs.chuoiDf  : biểu thức f'(x) (nếu tính bằng symbolic), ngược lại ''
%     hs.symbolic : true nếu đạo hàm tính bằng Symbolic Math Toolbox,
%                   false nếu xấp xỉ bằng sai phân trung tâm
%
%   Các cách nhập được chấp nhận:
%     'x^3 - x - 1'   'x^3 = x + 1'   'f(x) = exp(-x) - x'   'ln(x) + 2*x'
%     'e^x - 3'       '2x + 1' (tự thêm dấu nhân)
%   Chỉ dùng biến x và các hàm: sin cos tan cot sec csc asin acos atan
%   sinh cosh tanh exp log ln log10 log2 sqrt abs sign nthroot, hằng số pi, e.

s = strtrim(char(chuoi));
if isempty(s)
    error('TaoHamSo:rong', 'Chưa nhập hàm số.');
end
s = regexprep(s, '^\s*(f\s*\(\s*x\s*\)|y)\s*=\s*', '');
s = strrep(s, '**', '^');
if any(s == '=')
    vePhai = strsplit(s, '=');
    if numel(vePhai) ~= 2 || isempty(strtrim(vePhai{1})) || isempty(strtrim(vePhai{2}))
        error('TaoHamSo:dauBang', 'Phương trình chỉ được có một dấu "=".');
    end
    s = sprintf('(%s) - (%s)', strtrim(vePhai{1}), strtrim(vePhai{2}));
end
s = regexprep(s, '(?<![A-Za-z0-9_])ln\s*\(', 'log(');
% Thêm dấu nhân bị bỏ qua: 2x -> 2*x, (x+1)(x-1) -> (x+1)*(x-1), x(x+1) -> x*(x+1)
% (tạm đổi tên log10, log2 để chữ số trong tên hàm không bị xem là hệ số)
s = strrep(s, 'log10', 'LOGMUOI');
s = strrep(s, 'log2', 'LOGHAI');
s = regexprep(s, '(\d)(?![eE][\+\-]?\d)(\s*)([A-Za-z\(])', '$1*$3');
s = regexprep(s, '\)\s*([A-Za-z0-9\(])', ')*$1');
s = regexprep(s, '(?<![A-Za-z0-9_])x\s*\(', 'x*(');
s = strrep(s, 'LOGMUOI', 'log10');
s = strrep(s, 'LOGHAI', 'log2');
% Hằng số e đứng riêng -> exp(1)
s = regexprep(s, '(?<![A-Za-z0-9_\.])e(?![A-Za-z0-9_\(])', 'exp(1)');

% Kiểm tra tên biến, tên hàm (không cho chạy lệnh tùy ý)
choPhep = {'x', 'sin', 'cos', 'tan', 'cot', 'sec', 'csc', 'asin', 'acos', ...
    'atan', 'sinh', 'cosh', 'tanh', 'exp', 'log', 'log10', 'log2', 'sqrt', ...
    'abs', 'sign', 'nthroot', 'pi'};
boSo = regexprep(s, '(\d+\.?\d*|\.\d+)([eE][\+\-]?\d+)?', ' ');
ten = unique(regexp(boSo, '[A-Za-z_]\w*', 'match'));
sai = setdiff(ten, choPhep);
if ~isempty(sai)
    error('TaoHamSo:ten', ...
        ['Biểu thức có tên không hợp lệ: %s. Chỉ dùng biến x và các hàm ' ...
         'sin, cos, tan, exp, log (ln), sqrt, abs, ...'], strjoin(sai, ', '));
end

sv = regexprep(s, '(?<!\.)([\*/\^])', '.$1');
try
    f0 = str2func(['@(x) ' sv]);
    thu = f0([0.5, 1.5]);
    if ~isnumeric(thu)
        error('TaoHamSo:kieu', 'Biểu thức không cho giá trị số.');
    end
catch loi
    error('TaoHamSo:cuPhap', 'Biểu thức "%s" không hợp lệ: %s', s, loi.message);
end
if isscalar(thu)
    f = @(t) f0(t) + zeros(size(t));
else
    f = f0;
end

hs.f = f;
hs.chuoi = s;
hs.chuoiVector = sv;
hs.chuoiDf = '';
hs.symbolic = false;

% Đạo hàm: dùng Symbolic Math Toolbox nếu có, nếu không thì sai phân số
if coSymbolic()
    try
        xs = sym('x');
        fs = str2sym(s);
        d1 = diff(fs, xs);
        d2 = diff(d1, xs);
        g1 = matlabFunction(d1, 'Vars', xs);
        g2 = matlabFunction(d2, 'Vars', xs);
        hs.df = @(t) g1(t) + zeros(size(t));
        hs.d2f = @(t) g2(t) + zeros(size(t));
        hs.chuoiDf = char(d1);
        hs.symbolic = true;
        return
    catch
        % chuyển sang cách xấp xỉ số bên dưới
    end
end
h1 = @(t) 1e-6 * max(1, abs(t));
h2 = @(t) 1e-4 * max(1, abs(t));
hs.df = @(t) (f(t + h1(t)) - f(t - h1(t))) ./ (2 * h1(t));
hs.d2f = @(t) (f(t + h2(t)) - 2 * f(t) + f(t - h2(t))) ./ h2(t).^2;
end

function co = coSymbolic()
persistent daKiemTra
if isempty(daKiemTra)
    try
        daKiemTra = ~isempty(ver('symbolic')) && license('test', 'Symbolic_Toolbox');
    catch
        daKiemTra = false;
    end
end
co = daKiemTra;
end
