function C = corner_study()
%CORNER_STUDY  Where should the U and S pipes turn?  The corners are placed
%   0.1 m (at the wall), 1, 1.5 and 2 m from the side walls (about 20 minutes).
%   Writes ../results/pipe_corners.csv, report/tables/corners.tex and
%   report/figures/corners.png (soil temperature along the storage).
here = fileparts(mfilename('fullpath'));
par = pipe_setup();
[layouts, key, name] = all_layouts();
pick = find(ismember(key, {'P2','U2v','P3','S3v','P5','S5v'}));
dist = [0.1 1 1.5 2];
scen = {'charge', 'daily'};

C = table();  rows = {};  profile = cell(numel(dist), 2);
for c = pick
    for d = dist
        series = any(key{c}(1) == 'US');
        if ~series && d ~= par.bend, continue; end      % straight pipes have no corners
        p = par;  p.bend = d;  g = storage_grid(p);  m = layouts{c}(p, g);
        for s = 1:2
            o(s) = simulate_week(p, m, week_schedule(scen{s}), 60); %#ok<AGROW>
        end
        where = d;  text = sprintf('%.1f', d);
        if ~series, where = NaN;  text = '--'; end
        C = [C; table(string(key{c}), string(name{c}), where, m.length, o(1).Qr(25), ...
            o(1).Qr(end), o(1).E(end), o(2).charged, o(2).E(end), 'VariableNames', ...
            {'key','layout','corner_m','length_m','Qright_24h','Qright_week', ...
            'charge_stored_kWh','daily_charged_kWh','daily_stored_kWh'})]; %#ok<AGROW>
        rows(end+1,:) = {name{c}, text, sprintf('%.1f', m.length), sprintf('%.1f', o(1).Qr(25)), ...
            sprintf('%.0f', o(1).E(end)), sprintf('%.0f', o(2).charged), sprintf('%.0f', o(2).E(end))}; %#ok<AGROW>
        fprintf('%-16s corner %-4s  right wall %.1f degC  stored %.0f kWh  daily %.0f kWh\n', ...
            name{c}, text, o(1).Qr(25), o(1).E(end), o(2).E(end));
        % soil temperature of every column after 24 h of charging
        i2 = find(strcmp({'U2v','S3v'}, key{c}));
        if ~isempty(i2)
            soil = reshape(~m.isF, g.ny, g.nx);  area = (diff(g.y)'*diff(g.x)).*soil;
            Q = reshape(o(1).field(:,25), g.ny, g.nx);
            col = sum(area.*Q, 1)./sum(area, 1);
            col(sum(soil,1) < 0.9*g.ny) = NaN;           % leave out the vertical pieces
            profile{dist == d, i2} = [g.xc; col];
        end
    end
end
writetable(C, fullfile(here, '..', 'results', 'pipe_corners.csv'));
write_table(fullfile(here, '..', 'report', 'tables', 'corners.tex'), {'layout', 'corner [m]', ...
    'pipe [m]', 'right wall [$^\circ$C]', 'C: stored', 'D: charged', 'D: stored'}, rows, 'lrrrrrr');

f = newfig(1100, 400);  tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
ttl = {'U pipe', 'S pipe with 3 legs'};
for i2 = 1:2
    ax = nexttile(tl);  hold(ax, 'on');
    for k = 1:numel(dist)
        z = profile{k,i2};  ok = ~isnan(z(2,:));
        plot(ax, z(1,ok), z(2,ok), 'LineWidth', 1.5);
    end
    grid(ax, 'on');  xlabel(ax, 'x [m]');  ylabel(ax, 'mean soil temperature [\circC]');
    title(ax, [ttl{i2} ', 24 h of charging']);
    legend(ax, compose('corners %.1f m from the walls', dist), 'Location', 'best');
end
save_fig(f, fullfile(here, '..', 'report', 'figures', 'corners.png'));
end
