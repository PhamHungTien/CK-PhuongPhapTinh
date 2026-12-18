function v = DocVector(chuoi, ten)
%DOCVECTOR  Đọc một dãy số từ chuỗi người dùng nhập trong ô văn bản.
%
%   v = DocVector(chuoi)
%   v = DocVector(chuoi, ten)   % ten dùng trong thông báo lỗi, VD 'dữ liệu x'
%
%   Chấp nhận các cách nhập:
%     '1 2 3 4'   '1, 2, 3, 4'   '[1; 2; 3; 4]'   '0:0.25:1'   'pi/4 pi/2'
%   Dấu thập phân là dấu chấm (1.5). Dấu phẩy dùng để ngăn cách các số.

if nargin < 2
    ten = 'dữ liệu';
end
s = strtrim(char(chuoi));
if isempty(s)
    error('DocVector:rong', 'Chưa nhập %s.', ten);
end
% Chỉ cho phép chữ số, phép toán, dấu ngăn cách và hằng số pi, e (dạng 1e-3)
if ~isempty(regexp(s, '[^0-9eEpi\.\+\-\*/\^\(\)\[\]\s,;:]', 'once'))
    error('DocVector:kyTu', ...
        '%s chỉ được chứa số, VD: 1 2 3 hoặc 0:0.5:2 (dấu thập phân là dấu chấm).', ten);
end
s = regexprep(s, '[\[\]]', ' ');
s = strrep(s, ';', ',');
v = str2num(['[' s ']']); %#ok<ST2NM> chuỗi đã được lọc ký tự ở trên
if isempty(v) || ~isnumeric(v) || ~isreal(v) || any(~isfinite(v(:)))
    error('DocVector:khongDoc', 'Không đọc được %s. Ví dụ cách nhập: 1 2 3 4', ten);
end
v = v(:).';
end
