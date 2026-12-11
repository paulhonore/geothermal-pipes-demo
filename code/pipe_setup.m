function par = pipe_setup()
%PIPE_SETUP  All parameters of the pipe study. Units: m, kg, s, J, W, degC;
%   the discharging power is given in kW.
here = fileparts(mfilename('fullpath'));
addpath(here);

% storage: vertical cross section lx x ly, depth lz
par.lx = 10;  par.ly = 1;  par.lz = 10;          % [m]
par.dP = 0.02;                                   % pipe diameter [m]
par.rhoM = 2000; par.cM = 800;  par.kM = 1.59;   % soil
par.rhoF = 998;  par.cF = 4182; par.kF = 0.60;   % water
par.v0 = 1e-2;                                   % flow velocity, pump on [m/s]
par.lambdaG = 10;                                % bottom heat transfer [W/(m^2 K)]
par.Qg = 15;                                     % underground temperature

% operation
par.QinC = 40;         % inlet temperature, charging
par.Pdis = 25;         % discharging: heat taken from the storage [kW]
par.bend = 1.5;        % corners of U and S pipes: distance from the side walls [m]
par.Q0 = 10;           % initial temperature of the storage [degC]
end
