function m = s_pipe(nLegs, flow, par, g)
%S_PIPE  One S-shaped (serpentine) pipe with nLegs = 3, 4, 5 or 6 horizontal legs.
%   m = s_pipe(nLegs, flow)       system matrices (see build_system)
%   The path of the water is made by serpent_lanes.
%   flow = 'speed' : water moves with par.v0
%   flow = 'rate'  : same total flow as nLegs straight pipes (nLegs times faster)
if nargin < 1, nLegs = 3; end
if nargin < 2, flow = 'speed'; end
if nargin < 3, par = pipe_setup(); end
if nargin < 4, g = storage_grid(par); end
heights = {[], [], [0.8 0.5 0.2], [0.87 0.62 0.38 0.13], 0.9:-0.2:0.1, ...
           [0.92 0.75 0.58 0.42 0.25 0.08]};

v = par.v0;  if strcmp(flow, 'rate'), v = nLegs*par.v0; end
m = build_system(par, g, serpent_lanes(par, g, heights{nLegs}), v);
m.title = sprintf('S pipe with %d legs, same %s', nLegs, flow);  m.legs = nLegs;
end
