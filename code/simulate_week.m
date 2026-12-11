function out = simulate_week(par, m, modes, nSub)
%SIMULATE_WEEK  Implicit Euler: (I - tau*A_k) Q_new = Q + tau*f_k.
%   modes(h) : 1 charging   Qin = par.QinC
%              2 waiting (pump off)
%              3 discharging  Qin = Qo - par.Pdis/m.mc  (same power for all pipes)
%   nSub     : time steps per hour (default 60)
%   A discharging step which would send water below 0 degC into the storage is
%   replaced by waiting, so that no temperature can become negative.
%   out : hourly Qm, Qo, Qr [soil in the last metre before the right wall],
%         E [kWh stored since the start] and the fields;
%         charged, extracted, bottom [kWh], blocked [h], lowest [degC].
if nargin < 4, nSub = 60; end
tau = 3600/nSub;  I = speye(m.n);
dT = par.Pdis/m.mc;                             % cooling while discharging [K]
A = {m.A, m.Aoff, m.A + m.bin*m.Co};
f = {m.bin*par.QinC + m.bg*par.Qg, m.bg*par.Qg, -m.bin*dT + m.bg*par.Qg};
for k = unique([2, modes]), step{k} = decomposition(I - tau*A{k}, 'lu'); end %#ok<AGROW>

N = numel(modes);
Q = par.Q0*ones(m.n,1);  E0 = m.cap'*Q;
out = struct('Qm',zeros(1,N+1), 'Qo',zeros(1,N+1), 'Qr',zeros(1,N+1), 'E',zeros(1,N+1), ...
    'field',zeros(m.n,N+1), 'charged',0, 'extracted',0, 'bottom',0, 'blocked',0, 'lowest',par.Q0);
save_hour(1);
for h = 1:N
    for s = 1:nSub
        k = modes(h);
        Qnew = step{k}\(Q + tau*f{k});
        if k == 3 && m.Co*Qnew - dT < 0
            k = 2;  Qnew = step{2}\(Q + tau*f{2});
            out.blocked = out.blocked + 1/nSub;
        end
        Q = Qnew;
        if k == 1, out.charged = out.charged + m.mc*(par.QinC - m.Co*Q)/nSub; end
        if k == 3, out.extracted = out.extracted + par.Pdis/nSub; end
        out.bottom = out.bottom + 3600*((m.cap.*m.bg)'*(par.Qg - Q))/nSub;
        out.lowest = min(out.lowest, min(Q));
    end
    save_hour(h+1);
end
out.balance = out.E(end) - (out.charged - out.extracted + out.bottom);

    function save_hour(j)
        out.Qm(j) = m.C(1,:)*Q;  out.Qo(j) = m.Co*Q;  out.Qr(j) = m.Cr*Q;
        out.E(j) = m.cap'*Q - E0;  out.field(:,j) = Q;
    end
end
