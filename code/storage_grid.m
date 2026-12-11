function g = storage_grid(par, nl, rx)
%STORAGE_GRID  Rectangular cells covering the cross section, used by all layouts.
%   nl : number of cells across a pipe (default 2),
%   rx : refinement along the pipes (default 1).
%   Rows have the height dP/nl.  Columns are 10 cm wide, except at x = par.bend
%   and x = lx - par.bend, where the vertical pieces of the U and S pipes run:
%   there are nl columns of width dP/nl, so that a pipe is equally wide everywhere.
%   g.x, g.y : cell edges, g.xc, g.yc : cell centres, g.id(j,i) : cell number,
%   g.bendL, g.bendR : column numbers of the left and right vertical pieces.
if nargin < 2, nl = 2; end
if nargin < 3, rx = 1; end
h = par.dP/nl;
xB = [par.bend, par.lx - par.bend];                  % centres of the vertical pieces
x = (0:round(10*par.lx))/10;
for b = xB
    x = x(abs(x - b) > 0.05 + 1e-9);
    x = [x, b - 0.05, b + (0:nl)*h - par.dP/2, b + 0.05]; %#ok<AGROW>
end
x = uniquetol(x, 1e-9, 'DataScale', 1);
% refine along the pipes, but not the columns of the vertical pieces
F = x(1:end-1) + (0:rx-1)'/rx .* diff(x);
keep = true(size(F));
keep(2:end, min(abs((x(1:end-1) + x(2:end))/2 - xB'), [], 1) < par.dP/2) = false;
g.x = [reshape(F(keep), 1, []), x(end)];
g.y = linspace(0, par.ly, round(par.ly/h) + 1);
g.xc = (g.x(1:end-1) + g.x(2:end))/2;
g.yc = (g.y(1:end-1) + g.y(2:end))/2;
g.nx = numel(g.xc);  g.ny = numel(g.yc);  g.nl = nl;
g.id = reshape(1:g.nx*g.ny, g.ny, g.nx);
g.bendL = find(abs(g.xc - xB(1)) < par.dP/2);
g.bendR = find(abs(g.xc - xB(2)) < par.dP/2);
end
