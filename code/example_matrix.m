function example_matrix()
%EXAMPLE_MATRIX  The system matrix on a very small grid, for each structure.
%   A grid of 6 columns and 5 rows with pipes one cell wide shows which entries
%   come from conduction (all layouts alike up to the material) and which from
%   the flow (this is where straight, U and S pipes differ).  The same function
%   build_system as for the real storage is used.  Figure: report/figures/matrix.png
par = pipe_setup();
nx = 6;  ny = 5;
g = struct('x', 0:nx, 'y', 0:ny, 'nx', nx, 'ny', ny, 'nl', 1, 'id', reshape(1:nx*ny, ny, nx));
g.xc = 0.5:nx;  g.yc = 0.5:ny;
par.dP = 1;  par.lx = nx;                     % pipes one cell wide
id = g.id;
% straight: rows 2 and 4, both left to right
lanes{1} = {id(4,1:6), id(2,1:6)};
% U: row 4 to the right, down in column 6, row 2 back
lanes{2} = {[id(4,1:6), id(3,6), id(2,6:-1:1)]};
% S: row 5 right, down column 6, row 3 left, down column 1, row 1 right
lanes{3} = {[id(5,1:6), id(4,6), id(3,6:-1:1), id(2,1), id(1,1:6)]};
titles = {'2 straight pipes', 'U pipe', 'S pipe (3 legs)'};

f = newfig(1200, 760);  tl = tiledlayout(f, 2, 3, 'TileSpacing', 'compact');
for k = 1:3                                   % cell numbers and water path
    ax = nexttile(tl);  hold(ax, 'on');
    m = build_system(par, g, lanes{k}, par.v0);
    imagesc(ax, g.xc, g.yc, double(m.isF));  colormap(ax, [0.93 0.88 0.80; 0.68 0.82 0.98]);
    clim(ax, [0 1]);
    for c = 1:nx*ny
        [j, i] = ind2sub([ny nx], c);
        text(ax, g.xc(i), g.yc(j), sprintf('%d', c), 'HorizontalAlignment', 'center', 'FontSize', 9);
    end
    for l = 1:numel(lanes{k})
        [j, i] = ind2sub([ny nx], lanes{k}{l});
        plot(ax, g.xc(i) + 0.25, g.yc(j) + 0.28, 'b-', 'LineWidth', 1.5);
        plot(ax, g.xc(i(end)) + 0.25, g.yc(j(end)) + 0.28, 'bo', 'MarkerFaceColor', 'b');   % outlet
    end
    axis(ax, 'xy', 'equal');  xlim(ax, [0 nx]);  ylim(ax, [0 ny]);
    title(ax, [titles{k} ': cells and water path']);  ax.XTick = [];  ax.YTick = [];
end
for k = 1:3                                   % pattern of A
    ax = nexttile(tl);  hold(ax, 'on');
    m = build_system(par, g, lanes{k}, par.v0);
    [r, c] = find(m.Aoff);  plot(ax, c, r, 's', 'Color', [0.6 0.6 0.6], 'MarkerSize', 4, ...
        'MarkerFaceColor', [0.75 0.75 0.75]);
    D = m.A - m.Aoff;  [r, c] = find(D - spdiags(diag(D), 0, m.n, m.n));
    plot(ax, c, r, 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 6);
    set(ax, 'YDir', 'reverse');  axis(ax, 'square');  box(ax, 'on');
    xlim(ax, [0 m.n+1]);  ylim(ax, [0 m.n+1]);
    title(ax, 'A: conduction (gray), flow (red)');  xlabel(ax, 'column');  ylabel(ax, 'row');
    fprintf('%s: inlet cells %s, outlet cells %s\n', titles{k}, ...
        mat2str(find(m.bin)'), mat2str(find(m.Co)));
end
file = fullfile(fileparts(mfilename('fullpath')), '..', 'report', 'figures', 'matrix.png');
save_fig(f, file);
end
