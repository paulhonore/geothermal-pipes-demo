function m = u_pipes(nU, par, g)
%U_PIPES  nU = 2 or 3 U pipes above each other (layers), connected in parallel.
%   m = u_pipes(nU)               system matrices (see build_system)
%   Every U pipe has its inlet and outlet on the left and turns at
%   x = lx - par.bend.  The water moves with par.v0.
if nargin < 1, nU = 2; end
if nargin < 2, par = pipe_setup(); end
if nargin < 3, g = storage_grid(par); end
heights = {[], [0.87 0.62; 0.38 0.13], [0.92 0.75; 0.58 0.42; 0.25 0.08]};
y = heights{nU};                           % one row per U pipe: [upper lower]

lanes = {};
for p = 1:nU
    lanes = [lanes, serpent_lanes(par, g, y(p,:))]; %#ok<AGROW>
end
m = build_system(par, g, lanes, par.v0);
m.title = sprintf('%d U pipes', nU);  m.legs = 2*nU;
end
