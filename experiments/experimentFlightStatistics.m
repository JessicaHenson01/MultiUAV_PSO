clear;
clc;

projectRoot = fileparts(fileparts(mfilename('fullpath')));
outputDir = fullfile(projectRoot, 'results', 'final', 'E05_DistributedSimulation');

load(fullfile(outputDir, 'simulationResults.mat'), 'paths', 'params', 'returned');

numUAVs = numel(paths);
cellSize = params.cellSize;
speed = params.uavSpeed;
zScale = 1; % Assumed meters per vertical simulation unit

assert(numUAVs == 4, 'Expected four recorded trajectories.');
assert(numel(returned) == numUAVs && speed > 0 && cellSize > 0);

distance2D = zeros(numUAVs, 1);
distance3D = zeros(numUAVs, 1);

for u = 1:numUAVs
    path = paths{u};
    assert(size(path, 2) == 3 && all(isfinite(path(:))));

    dx = diff(path(:, 1)) * cellSize;
    dy = diff(path(:, 2)) * cellSize;
    dz = diff(path(:, 3)) * zScale;

    distance2D(u) = sum(sqrt(dx.^2 + dy.^2));
    distance3D(u) = sum(sqrt(dx.^2 + dy.^2 + dz.^2));
end

time2D = distance2D / speed;
time3D = distance3D / speed;

UAV = (1:numUAVs)';

statistics = table(UAV, distance2D, time2D, distance3D, time3D, returned(:), ...
    'VariableNames', {'UAV', 'Estimated2DDistance_m', 'Estimated2DTime_s', ...
    'Estimated3DDistance_m', 'Estimated3DTime_s', 'AtInitialLocation'});

% Published values from Ahmed et al. (2021), Table 6
published2D = [3152; 3155; 3184; 3052];
published3D = [3159; 3164; 3195; 3056];
publishedTime2D = [315.2; 315.5; 318.4; 305.2];
publishedTime3D = [315.9; 316.4; 319.5; 305.6];

comparison = table(UAV, published2D, distance2D, publishedTime2D, time2D, ...
    published3D, distance3D, publishedTime3D, time3D, returned(:), ...
    'VariableNames', {'UAV', 'Published2DDistance_m', 'Estimated2DDistance_m', ...
    'Published2DTime_s', 'Estimated2DTime_s', 'Published3DDistance_m', ...
    'Estimated3DDistance_m', 'Published3DTime_s', 'Estimated3DTime_s', ...
    'AtInitialLocation'});

assert(all(distance3D >= distance2D - 1e-9));

fprintf('Estimated lengths and constant-speed durations of recorded synthetic paths.\n');
fprintf('Assumed scale: %.1f m per horizontal unit, %.1f m per vertical unit.\n', ...
    cellSize, zScale);
fprintf('These are not measured flight distances or times.\n\n');

disp(statistics);
disp(comparison);

writetable(statistics, fullfile(outputDir, 'flightStatistics.csv'));
writetable(comparison, fullfile(outputDir, 'flightStatisticsComparison.csv'));

save(fullfile(outputDir, 'flightStatistics.mat'), ...
    'statistics', 'comparison', 'cellSize', 'zScale', 'speed');
