function lanes = serpent_lanes(par, g, y)
%SERPENT_LANES  Lanes of one serpentine pipe through the leg heights y (top
%   first).  The water enters at the left wall, runs to the right, goes down at
%   x = lx - par.bend, runs to the left, goes down at x = par.bend, and so on.
%   The last leg ends at a side wall (odd number of legs: right, even: left).
nLegs = numel(y);  nl = g.nl;
row = arrayfun(@(h) find(g.yc > h - par.dP/2, 1), y);   % lowest row of each leg

lanes = cell(1, nl);
for l = 1:nl
    cells = [];  from = 1;
    for k = 1:nLegs
        right = mod(k, 2) == 1;            % odd legs run to the right
        if right, r = row(k) + l - 1; else, r = row(k) + nl - l; end
        if k < nLegs                       % leg ends at a bend
            if right, to = g.bendR(l); else, to = g.bendL(l); end
        else                               % last leg ends at a side wall
            if right, to = g.nx; else, to = 1; end
        end
        step = sign(to - from);
        cells = [cells, g.id(r, from:step:to)]; %#ok<AGROW>
        if k < nLegs                       % vertical piece to the next leg
            if mod(k+1, 2) == 1, next = row(k+1) + l - 1; else, next = row(k+1) + nl - l; end
            cells = [cells, g.id(r-1 : -1 : next+1, to)']; %#ok<AGROW>
            from = to;
        end
    end
    lanes{l} = cells;
end
end
