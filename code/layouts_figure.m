function layouts_figure(file)
%LAYOUTS_FIGURE  The pipe structures of the storage side by side in one row:
%   straight pipes, U pipe and S pipe with the direction of the flow.
%   layouts_figure          writes report/figures/layouts.png (a few seconds)
%   layouts_figure(file)    writes the figure to the given file
here = fileparts(mfilename('fullpath'));
if nargin < 1, file = fullfile(here, '..', 'report', 'figures', 'layouts.png'); end
par = pipe_setup();  g = storage_grid(par);
M = {straight_pipes(3, par, g), u_pipe('speed', par, g), s_pipe(5, 'speed', par, g)};
heading = {'(a) 3 straight pipes', '(b) U pipe', '(c) S pipe with 5 legs'};
water = [0.10 0.35 0.80];

f = newfig(1100, 290);  tl = tiledlayout(f, 1, 3, 'TileSpacing','compact', 'Padding','compact');
for p = 1:numel(M)
    m = M{p};  ax = nexttile(tl);  hold(ax, 'on');
    rectangle(ax, 'Position', [0 0 par.lx par.ly], 'FaceColor', [0.95 0.92 0.86], ...
        'EdgeColor', 'none');                                       % soil
    for l = 1:g.nl:numel(m.lanes)                    % first lane of every pipe
        [j, i] = ind2sub([g.ny g.nx], m.lanes{l});
        x = g.xc(i);  y = g.yc(j);
        plot(ax, x, y, '-', 'Color', water, 'LineWidth', 2);
        arrows(ax, x(:), y(:));
    end
    xlim(ax, [0 par.lx]);  ylim(ax, [0 par.ly]);  box(ax, 'on');  set(ax, 'Layer', 'top');
    xticks(ax, 0:2:par.lx);  title(ax, heading{p});  xlabel(ax, 'x [m]');
    if p == 1, ylabel(ax, 'y [m]'); end
end
save_fig(f, file);
end

function arrows(ax, x, y)
%ARROWS  Triangles along every horizontal and vertical piece of a pipe.
dx = sign(diff(x));  dy = sign(diff(y));
first = [1; find(diff(dx) ~= 0 | diff(dy) ~= 0) + 1];   % first step of a piece
last = [first(2:end) - 1; numel(dx)];                   % last step of a piece
for k = 1:numel(first)
    a = first(k);  b = last(k) + 1;
    if dx(a) ~= 0                                       % horizontal leg
        if abs(x(b) - x(a)) < 2, continue; end
        xa = x(a) + [0.3 0.7]*(x(b) - x(a));  ya = [y(a) y(a)];
        if dx(a) > 0, mark = '>'; else, mark = '<'; end
    else                                                % vertical piece
        if abs(y(b) - y(a)) < 0.1, continue; end
        xa = x(a);  ya = (y(a) + y(b))/2;
        if dy(a) > 0, mark = '^'; else, mark = 'v'; end
    end
    plot(ax, xa, ya, mark, 'MarkerSize', 6, 'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
end
end
