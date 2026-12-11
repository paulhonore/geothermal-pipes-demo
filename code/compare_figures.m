function compare_figures()
%COMPARE_FIGURES  Figures of the comparison, from
%   ../results/pipe_comparison.mat (made by compare_pipes).
here = fileparts(mfilename('fullpath'));
figs = fullfile(here, '..', 'report', 'figures');
if ~isfolder(figs), mkdir(figs); end
load(fullfile(here, '..', 'results', 'pipe_comparison.mat'), 'W', 'key', 'name', 'scen', 'label');
par = pipe_setup();  g = storage_grid(par);
layouts = all_layouts();  n = numel(layouts);
for c = 1:n, M(c) = layouts{c}(par, g); end %#ok<AGROW>
col = @(k) find(strcmp(key, k));

%% figure: stored heat over the week
colour = lines(5);
for s = 1:numel(scen)
    f = newfig(1100, 460);  tl = tiledlayout(f, 1, 2, 'TileSpacing','compact');
    for series = 0:1
        ax = nexttile(tl);  hold(ax, 'on');  entry = {};
        for c = 1:n
            isSeries = any(key{c}(1) == 'US');
            if c > 1 && isSeries ~= series, continue; end
            style = '-';  if key{c}(end) == 'q', style = '--'; end
            line = colour(M(c).legs, :);  if c == 1, line = [0 0 0]; end
            plot(ax, 0:168, W(s,c).E, style, 'Color', line, 'LineWidth', 1.5);
            entry{end+1} = name{c}; %#ok<AGROW>
        end
        all = [W(s,:).E];
        ylim(ax, [min(all) - 20, max(all) + 20]);  xlim(ax, [0 168]);  xticks(ax, 0:24:168);
        grid(ax, 'on');  xlabel(ax, 'time [h]');  legend(ax, entry, 'Location', 'best', 'FontSize', 8);
        if series, title(ax, 'pipes in series (U and S)'); else
            title(ax, 'straight pipes in parallel');  ylabel(ax, 'stored heat since the start [kWh]'); end
    end
    title(tl, label{s});
    save_fig(f, fullfile(figs, [scen{s} '.png']));
end

%% figure: heat against the number of legs
f = newfig(1100, 380);  tl = tiledlayout(f, 1, 2, 'TileSpacing','compact');
pick = {'charge', 'stored', 'heat stored after one week of charging';
        'daily', 'charged', 'heat taken up during the daily cycle'};
for p = 1:2
    s = find(strcmp(scen, pick{p,1}));
    if p == 1, v = arrayfun(@(o) o.E(end), W(s,:)); else, v = arrayfun(@(o) o.charged, W(s,:)); end
    ax = nexttile(tl);  hold(ax, 'on');
    plot(ax, [1 2 3 5], v([col('I1') col('P2') col('P3') col('P5')]), 'o-', 'LineWidth', 1.5);
    plot(ax, [1 2 3 5], v([col('I1') col('U2v') col('S3v') col('S5v')]), 's-', 'LineWidth', 1.5);
    plot(ax, [1 2 3 5], v([col('I1') col('U2q') col('S3q') col('S5q')]), 'd--', 'LineWidth', 1.5);
    grid(ax, 'on');  xticks(ax, [1 2 3 5]);  xlabel(ax, 'number of legs');
    ylabel(ax, 'kWh');  title(ax, pick{p,3});
    legend(ax, {'parallel', 'series, same speed', 'series, same flow'}, 'Location', 'northwest');
end
save_fig(f, fullfile(figs, 'legs.png'));

%% figure: path of the water
layouts_figure(fullfile(figs, 'layouts.png'));
end
