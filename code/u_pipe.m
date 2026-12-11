function m = u_pipe(flow, par, g)
%U_PIPE  One U-shaped pipe: top leg to the right, down at x = lx - par.bend,
%   bottom leg back to the left wall.
%   m = u_pipe(flow)              system matrices (see build_system)
%   flow = 'speed' : water moves with par.v0 (half the flow of 2 straight pipes)
%   flow = 'rate'  : same total flow as 2 straight pipes, so twice the speed
if nargin < 1, flow = 'speed'; end
if nargin < 2, par = pipe_setup(); end
if nargin < 3, g = storage_grid(par); end
top = find(g.yc > 0.75 - par.dP/2, 1);     % lowest row of the upper leg
bot = find(g.yc > 0.25 - par.dP/2, 1);     % lowest row of the lower leg
nl = g.nl;

lanes = cell(1, nl);
for l = 1:nl
    % lane 1 is the inner lane of the bend, lane nl the outer one
    rowTop = top + l - 1;                  % outer lane lies highest on top ...
    rowBot = bot + nl - l;                 % ... and lowest at the bottom
    col = g.bendR(l);
    leg1 = g.id(rowTop, 1:col);                        % to the right
    down = g.id(rowTop-1 : -1 : rowBot+1, col)';       % down
    leg2 = g.id(rowBot, col:-1:1);                     % back to the left
    lanes{l} = [leg1, down, leg2];
end

v = par.v0;  if strcmp(flow, 'rate'), v = 2*par.v0; end
m = build_system(par, g, lanes, v);
m.title = sprintf('U pipe, same %s', flow);  m.legs = 2;
end
