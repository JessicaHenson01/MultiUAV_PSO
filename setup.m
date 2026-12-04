function setup()

rootDir = fileparts(mfilename('fullpath'));

addpath(genpath(fullfile(rootDir, 'src')));
addpath(fullfile(rootDir, 'tests'));
addpath(fullfile(rootDir, 'experiments'));

fprintf('Project paths initialized.\n');

end