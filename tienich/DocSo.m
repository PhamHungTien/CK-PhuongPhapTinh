function v = DocSo(chuoi, ten)
%DOCSO  Đọc một số từ ô văn bản (chấp nhận biểu thức như pi/2, 1e-4).
%
%   v = DocSo('pi/2', 'cận trên b')

if nargin < 2
    ten = 'giá trị';
end
v = DocVector(chuoi, ten);
if numel(v) ~= 1
    error('DocSo:khongPhaiMotSo', '%s phải là một số.', ten);
end
end
