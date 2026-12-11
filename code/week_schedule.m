function [modes, label] = week_schedule(name)
%WEEK_SCHEDULE  Operation of one week, hour by hour:
%   1 charging, 2 waiting (pump off), 3 discharging.
switch name
    case 'charge'
        modes = ones(1, 168);
        label = 'charging all week';
    case 'pauses'
        modes = repmat([ones(1,8) 2*ones(1,4)], 1, 14);
        label = 'charging with pauses: 8 h charging, 4 h waiting';
    case 'daily'
        day = [2*ones(1,8) ones(1,8) 2*ones(1,2) 3*ones(1,6)];
        modes = repmat(day, 1, 7);
        label = 'every day: charge 8-16 h, discharge 18-24 h';
    case 'blocks'
        modes = [ones(1,72) 2*ones(1,48) 3*ones(1,48)];
        label = '3 days charging, 2 days waiting, 2 days discharging';
    otherwise
        error('Unknown schedule "%s".', name);
end
end
