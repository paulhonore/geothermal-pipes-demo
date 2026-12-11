function m = build_system(par, g, lanes, v)
%BUILD_SYSTEM  System matrices of the storage for given pipes.
%   m = build_system(par, g, lanes, v)
%   lanes : cell array.  Each entry lists, in flow direction, the cell numbers
%           of one lane (a strip of cells one cell wide) from inlet to outlet.
%   v     : flow velocity [m/s]
%   Pump on :  dQ/dt = m.A*Q    + m.bin*Qin + m.bg*Qg
%   Pump off:  dQ/dt = m.Aoff*Q + m.bg*Qg
%   Outlet temperature  Qo = m.Co*Q,   means [soil; fluid] = m.C*Q
%   Mean soil temperature in the last metre before the right wall: m.Cr*Q
n = g.nx*g.ny;  id = g.id;
dx = diff(g.x);  dy = diff(g.y)';

% 1 material of every cell
isF = false(g.ny, g.nx);
for k = 1:numel(lanes), isF(lanes{k}) = true; end
kap = par.kM*ones(g.ny, g.nx);                 kap(isF) = par.kF;
rc  = par.rhoM*par.cM*ones(g.ny, g.nx);        rc(isF)  = par.rhoF*par.cF;
C = rc.*(dy*dx);                       % heat capacity per metre depth [J/(K m)]

% 2 conduction: two half cells in series between neighbouring centres
Gx = dy  ./ (dx(1:end-1)./(2*kap(:,1:end-1)) + dx(2:end)./(2*kap(:,2:end)));
Gy = dx ./ (dy(1:end-1)./(2*kap(1:end-1,:)) + dy(2:end)./(2*kap(2:end,:)));
a = [reshape(id(:,1:end-1),[],1); reshape(id(1:end-1,:),[],1)];
b = [reshape(id(:,2:end),[],1);   reshape(id(2:end,:),[],1)];
G = [Gx(:); Gy(:)];
K = sparse([a; b], [b; a], [G; G], n, n);
K = K - spdiags(sum(K,2), 0, n, n);
% bottom: heat exchange with the underground
Gb = zeros(n,1);
Gb(id(1,:)) = dx ./ (1/par.lambdaG + dy(1)./(2*kap(1,:)));
K = K - spdiags(Gb, 0, n, n);

% 3 convection (upwind): every cell receives water from the cell before it
W = par.rhoF*par.cF*v*(par.dP/g.nl);   % heat capacity rate of one lane [W/(K m)]
from = [];  to = [];  first = [];  last = [];
for k = 1:numel(lanes)
    s = lanes{k}(:);
    from = [from; s(1:end-1)]; %#ok<AGROW>
    to   = [to;   s(2:end)];   %#ok<AGROW>
    first = [first; s(1)];     %#ok<AGROW>
    last  = [last;  s(end)];   %#ok<AGROW>
end
wet = [first; to];                     % all pipe cells
Adv = sparse(to, from, W, n, n) - sparse(wet, wet, W, n, n);
w = sparse(first, 1, W, n, 1);         % inflow of the inlet cells

% 4 divide by the capacities
Ci = spdiags(1./C(:), 0, n, n);
m.A    = Ci*(K + Adv);
m.Aoff = Ci*K;
m.bin  = Ci*w;
m.bg   = Ci*Gb;
m.Co   = sparse(1, last, 1/numel(last), 1, n);
area = dy*dx;
soil = area(:)'.*~isF(:)';  fluid = area(:)'.*isF(:)';
m.C    = [soil/sum(soil); fluid/sum(fluid)];
right  = soil .* reshape(repmat(g.xc > g.x(end) - 1, g.ny, 1), 1, []);
m.Cr   = right/max(sum(right), eps);
m.cap  = C(:)*par.lz/3.6e6;            % heat capacity of every cell [kWh/K]
m.mc   = W*numel(lanes)*par.lz/1000;   % heat capacity rate of all pipes [kW/K]
m.n = n;  m.isF = isF;  m.lanes = lanes;  m.g = g;  m.v = v;
m.length = sum(fluid)/par.dP;          % total pipe length [m]
m.pump = m.length/par.lx*(v/par.v0)^2; % pumping power / one straight pipe (laminar)
end
