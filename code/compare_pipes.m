function T = compare_pipes()
%COMPARE_PIPES  One week with straight, U and S pipes: can the storage take up
%   more heat?  Runs the ten layouts for four weekly plans (about 20 minutes),
%   writes ../results/pipe_comparison.csv and .mat and calls compare_figures.
here = fileparts(mfilename('fullpath'));
res = fullfile(here, '..', 'results');
if ~isfolder(res), mkdir(res); end
par = pipe_setup();  g = storage_grid(par);
[layouts, key, name] = all_layouts();
scen = {'charge', 'pauses', 'daily', 'blocks'};
n = numel(layouts);

T = table();
for c = 1:n, M(c) = layouts{c}(par, g); end %#ok<AGROW>
for s = 1:numel(scen)
    [modes, label{s}] = week_schedule(scen{s}); %#ok<AGROW>
    for c = 1:n
        o = simulate_week(par, M(c), modes, 60);
        W(s,c) = o; %#ok<AGROW>
        T = [T; table(string(scen{s}), string(key{c}), string(name{c}), M(c).legs, M(c).length, ...
            M(c).v, M(c).mc, M(c).pump, o.charged, o.extracted, o.bottom, o.E(end), max(o.E), ...
            o.Qm(end), o.Qr(end), o.lowest, o.blocked, 'VariableNames', {'schedule','key','layout','legs', ...
            'length_m','speed_ms','mc_kWK','pump_rel','charged_kWh','extracted_kWh','bottom_kWh', ...
            'stored_end_kWh','stored_max_kWh','Qm_end','Qright_end','Tmin','blocked_h'})]; %#ok<AGROW>
        fprintf('%-7s %-16s charged %7.1f  extracted %7.1f  stored %7.1f  blocked %5.1f h\n', ...
            scen{s}, name{c}, o.charged, o.extracted, o.E(end), o.blocked);
    end
end
writetable(T, fullfile(res, 'pipe_comparison.csv'));
save(fullfile(res, 'pipe_comparison.mat'), 'T', 'W', 'key', 'name', 'scen', 'label', '-v7.3');
compare_figures;
end
