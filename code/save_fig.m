function save_fig(f, file)
%SAVE_FIG  Export a figure for the paper and close it.
exportgraphics(f, file, 'Resolution', 170);
close(f);
end
