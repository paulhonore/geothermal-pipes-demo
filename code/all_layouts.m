function [L, key, name] = all_layouts()
%ALL_LAYOUTS  The ten layouts of the comparison, each as a function @(par, g).
L = {@(p,g) straight_pipes(1,p,g)
     @(p,g) straight_pipes(2,p,g)
     @(p,g) u_pipe('speed',p,g)
     @(p,g) u_pipe('rate',p,g)
     @(p,g) straight_pipes(3,p,g)
     @(p,g) s_pipe(3,'speed',p,g)
     @(p,g) s_pipe(3,'rate',p,g)
     @(p,g) straight_pipes(5,p,g)
     @(p,g) s_pipe(5,'speed',p,g)
     @(p,g) s_pipe(5,'rate',p,g)};
key = {'I1','P2','U2v','U2q','P3','S3v','S3q','P5','S5v','S5q'};
name = {'1 straight','2 straight','U, same speed','U, same flow','3 straight', ...
        'S3, same speed','S3, same flow','5 straight','S5, same speed','S5, same flow'};
end
