function write_table(file, header, rows, align)
%WRITE_TABLE  Write a LaTeX tabular.
%   header : cell row of column titles (LaTeX), rows : cell array of strings
if nargin < 4, align = ['l' repmat('r', 1, numel(header)-1)]; end
fid = fopen(file, 'w');
fprintf(fid, '\\begin{tabular}{%s}\n\\toprule\n', align);
fprintf(fid, '%s \\\\\n\\midrule\n', strjoin(header, ' & '));
for i = 1:size(rows,1)
    fprintf(fid, '%s \\\\\n', strjoin(rows(i,:), ' & '));
end
fprintf(fid, '\\bottomrule\n\\end{tabular}\n');
fclose(fid);
end
