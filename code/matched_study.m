function T = matched_study(nl)
%MATCHED_STUDY  Which pipe topology is best at equal length, diameter and
%   pumping power?  Runs the layouts of matched_cases for the weekly plans.
%   matched_study        two cells across the pipe, four weeks (about 20 min);
%                        writes ../results/pipe_matched.csv, a table and figures
%   matched_study(4)     finer grid, two weeks; writes pipe_matched_finer.csv
if nargin < 1, nl = 2; end
here = fileparts(mfilename('fullpath'));
res = fullfile(here, '..', 'results');
C = matched_cases();  n = size(C,1);
scen = {'charge', 'pauses', 'daily', 'blocks'};
if nl > 2, scen = {'charge', 'daily'}; end

T = table();
for c = 1:n
    [m, par] = matched_pipe(C{c,1:3}, pipe_setup(), nl);
    assert(abs(m.length - C{c,3}) < 0.05, '%s: length %.2f m', C{c,5}, m.length);
    M(c) = m;  bend(c) = par.bend; %#ok<AGROW>
    if strcmp(C{c,1}, 'straight'), bend(c) = NaN; end
    for s = 1:numel(scen)
        o = simulate_week(par, m, week_schedule(scen{s}), 60);
        W(s,c) = o; %#ok<AGROW>
        T = [T; table(string(scen{s}), string(C{c,4}), string(C{c,5}), C{c,3}, m.length, ...
            bend(c), m.mc, m.pump, o.charged, o.extracted, o.E(end), o.Qm(end), o.Qr(25), ...
            o.blocked, 'VariableNames', {'schedule','key','layout','group_m','length_m', ...
            'corner_m','mc_kWK','pump_rel','charged_kWh','extracted_kWh','stored_end_kWh', ...
            'Qm_end','Qright_24h','blocked_h'})]; %#ok<AGROW>
        fprintf('%-7s %2d m %-17s corner %4.2f  pump %4.2f  charged %7.1f  stored %7.1f  blocked %5.1f\n', ...
            scen{s}, C{c,3}, C{c,5}, bend(c), m.pump, o.charged, o.E(end), o.blocked);
    end
end
if nl > 2
    writetable(T, fullfile(res, 'pipe_matched_finer.csv'));  return
end
writetable(T, fullfile(res, 'pipe_matched.csv'));
save(fullfile(res, 'pipe_matched.mat'), 'T', 'W', 'C', '-v7.3');
write_outputs(here, C, M, W, bend);
end

function write_outputs(here, C, M, W, bend)
% table and figures of the comparison at equal length
figs = fullfile(here, '..', 'report', 'figures');
rows = {};  last = 0;
for c = 1:size(C,1)
    if C{c,3} ~= last
        rows(end+1,:) = {sprintf('\\emph{total length %d m}', C{c,3}), '', '', '', '', '', '', ''}; %#ok<AGROW>
        last = C{c,3};
    end
    corner = '--';  if ~isnan(bend(c)), corner = sprintf('%.2f', bend(c)); end
    rows(end+1,:) = {['\quad ' C{c,5}], corner, sprintf('%.1f', M(c).pump), ...
        sprintf('%.1f', M(c).mc), sprintf('%.0f', W(1,c).E(end)), sprintf('%.0f', W(2,c).E(end)), ...
        sprintf('%.0f', W(3,c).charged), sprintf('%.0f', W(3,c).E(end))}; %#ok<AGROW>
end
write_table(fullfile(here, '..', 'report', 'tables', 'matched.tex'), {'layout', 'corner [m]', 'pump', ...
    '$\dot mc$', 'C: stored', 'P: stored', 'D: charged', 'D: stored'}, rows, 'lrrrrrrr');

pick = find([C{:,3}] == 30);
f = newfig(1100, 520);  tl = tiledlayout(f, 2, 2, 'TileSpacing', 'compact');
for c = pick
    ax = nexttile(tl);  plot_field(ax, M(c), W(1,c).field(:,5));
    title(ax, [C{c,5} ' (30 m), 4 h of charging']);
end
cb = colorbar(ax);  cb.Layout.Tile = 'east';  ylabel(cb, '\circC');
save_fig(f, fullfile(figs, 'matched_fields.png'));

f = newfig(1100, 420);  tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
week = {1, 'charging all week'; 3, 'daily: charging and discharging'};
for p = 1:2
    ax = nexttile(tl);  hold(ax, 'on');
    for c = pick, plot(ax, 0:168, W(week{p,1},c).E, 'LineWidth', 1.5); end
    grid(ax, 'on');  xlim(ax, [0 168]);  xticks(ax, 0:24:168);  xlabel(ax, 'time [h]');
    ylabel(ax, 'stored heat [kWh]');  title(ax, week{p,2});
    legend(ax, C(pick,5), 'Location', 'southeast');
end
title(tl, 'total pipe length 30 m, same diameter and pumping power');
save_fig(f, fullfile(figs, 'matched.png'));
end
