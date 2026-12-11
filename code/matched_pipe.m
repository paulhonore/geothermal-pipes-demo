function [m, par] = matched_pipe(kind, n, len, par, nl, rx)
%MATCHED_PIPE  A layout whose total pipe length is len [m].
%   kind : 'straight' (n pipes), 'U' (n U pipes) or 'S' (n legs)
%   The corners of U and S pipes are moved until the total length is len; the
%   distance from the side walls is returned in par.bend.  All pipes have the
%   diameter par.dP and the water speed par.v0, so layouts of equal length also
%   need the same pumping power.
if nargin < 4, par = pipe_setup(); end
if nargin < 5, nl = 2; end
if nargin < 6, rx = 1; end
if ~strcmp(kind, 'straight')
    % the length is linear in the corner distance: two trials are enough
    L = zeros(1,2);
    for k = 1:2
        par.bend = k;  L(k) = build(storage_grid(par)).length;
    end
    par.bend = round(max(0.1, 1 + (len - L(1))/(L(2) - L(1))), 2);
end
m = build(storage_grid(par, nl, rx));

    function m = build(g)
        switch kind
            case 'straight', m = straight_pipes(n, par, g);
            case 'S',        m = s_pipe(n, 'speed', par, g);
            case 'U'
                if n == 1, m = u_pipe('speed', par, g); else, m = u_pipes(n, par, g); end
        end
    end
end
