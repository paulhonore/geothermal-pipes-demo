function run_all(part)
%RUN_ALL  Repeat the computations of this repository.
%   run_all            main file: all figures and tables of the report
%   run_all('quick')   test of about 1 minute: Figures 1 and 2 only
%
%   Paul Honore Takam, https://orcid.org/0000-0002-1807-0088
if nargin < 1, part = 'all'; end
part = validatestring(part, {'quick', 'all'});
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'code'));
start = tic;

layouts_figure;                    % report/figures/layouts.png
example_matrix;                    % report/figures/matrix.png
if strcmp(part, 'all')
    compare_pipes;                 % ten layouts, four weekly plans
    matched_study;                 % equal length and pumping power
    matched_study(4);              % the same on the finer grid
    corner_study;                  % position of the bends
end
fprintf('run_all(''%s'') finished after %.1f minutes\n', part, toc(start)/60);
end
