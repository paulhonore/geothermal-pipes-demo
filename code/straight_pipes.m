function m = straight_pipes(nP, par, g)
%STRAIGHT_PIPES  nP straight pipes in parallel (nP = 1, 2, 3 or 5).
%   m = straight_pipes(nP)        system matrices (see build_system)
%   Every pipe has its own inlet on the left and outlet on the right.  All
%   pipes get the same inlet temperature; the outlet temperature is the mean.
if nargin < 1, nP = 3; end
if nargin < 2, par = pipe_setup(); end
if nargin < 3, g = storage_grid(par); end
heights = {0.5, [0.75 0.25], [0.8 0.5 0.2], [], 0.9:-0.2:0.1};
y = heights{nP};

lanes = {};
for p = 1:nP
    bottomRow = find(g.yc > y(p) - par.dP/2, 1);
    for l = 1:g.nl
        row = bottomRow + l - 1;
        lanes{end+1} = g.id(row, 1:g.nx); %#ok<AGROW>   left to right
    end
end

m = build_system(par, g, lanes, par.v0);
m.title = sprintf('%d straight pipe(s)', nP);  m.legs = nP;
end
