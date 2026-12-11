function plot_field(ax, m, Q)
%PLOT_FIELD  Temperature in the cross section; the pipes are outlined in grey.
g = m.g;
Z = reshape(Q, g.ny, g.nx);
pcolor(ax, g.x, g.y, Z([1:end end], [1:end end]));  shading(ax, 'flat');
hold(ax, 'on');
lanes = m.lanes([1 end]);                      % first and last lane
if m.title(1) >= '0' && m.title(1) <= '9', lanes = m.lanes; end
for k = 1:numel(lanes)
    [j, i] = ind2sub([g.ny g.nx], lanes{k});
    plot(ax, g.xc(i), g.yc(j), 'Color', [0.35 0.38 0.42], 'LineWidth', 0.8);
end
clim(ax, [0 40]);  colormap(ax, turbo);
xlabel(ax, 'x [m]');  ylabel(ax, 'y [m]');
end
