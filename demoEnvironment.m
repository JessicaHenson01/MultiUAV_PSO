clear;
clc;
close all;

% Initialize Simulation
params = parameters();
rng(params.seed);

env = createEnviornment(params);
plotEnviornment(env);

% Display Simulation Information
fprintf('Environment initialized successfully.\n');
fprintf('Grid size: %d x %d\n', ...
    env.gridSize(1), env.gridSize(2));

fprintf('Max terrain height: %.4f\n', max(env.Z(:)));
fprintf('Min terrain height: %.4f\n', min(env.Z(:)));
fprintf('Number of terrain samples: %d\n', numel(env.Z));

disp('Multi-UAV PSO Simulation');
disp(params);

% Environmental Risk Map
figure;

dx = diff(env.xLim) / env.gridSize(2);
dy = diff(env.yLim) / env.gridSize(1);

imagesc([env.xLim(1) + dx/2, env.xLim(2) - dx/2], ...
        [env.yLim(1) + dy/2, env.yLim(2) - dy/2], ...
        env.riskMap);

set(gca, 'YDir', 'normal');

axis equal;
axis tight;

xlabel('X coord');
ylabel('Y coord');

title('Environmental Risk Map');

colormap(gca, parula(5));
clim([0.5, 5.5]);

cb = colorbar;
cb.Ticks = 1:5;
cb.Label.String = 'Environmental Risk';

xlim(env.xLim);
ylim(env.yLim);

% Environment Validation
assert(all(isfinite(env.Z(:))), 'Terrain contains invalid values.');
assert(all(env.Z(:) >= 0), 'Terrain contains negative heights.');
assert(max(env.Z(:)) <= env.zLim(2), 'Terrain exceeds operational altitude.');
assert(isequal(size(env.Z), [params.terrainResolution, params.terrainResolution]), 'Incorrect terrain dimensions.');
disp('All environment validation tests passed.');

% Environmental Risk Validation
assert(isequal(size(env.riskMap), params.gridSize), 'Incorrect risk map dimensions.');
assert(all(isfinite(env.riskMap(:))), 'Risk map contains invalid values.');
assert(all(env.riskMap(:) >= params.riskRange(1)), 'Risk values below minimum allowed risk.');
assert(all(env.riskMap(:) <= params.riskRange(2)), 'Risk values above maximum allowed risk.');

fprintf('\nEnvironmental Risk Map\n');
fprintf('Minimum risk: %.2f\n', min(env.riskMap(:)));
fprintf('Maximum risk: %.2f\n', max(env.riskMap(:)));
fprintf('Average risk: %.4f\n', mean(env.riskMap(:)));
disp('All environmental risk validation tests passed.');

% Surveillance Area Importance Map
figure;

imagesc([env.xLim(1) + dx/2, env.xLim(2) - dx/2], [env.yLim(1) + dy/2, env.yLim(2) - dy/2], env.SAIMap);

set(gca, 'YDir', 'normal');

axis equal;
axis tight;

xlabel('X coord');
ylabel('Y coord');

title('Surveillance Area Importance Map');

colormap(gca, parula(11));
clim([0, 11]);

cb = colorbar;
cb.Ticks = [0, 4, 7, 10];
cb.Label.String = 'Area Importance';

xlim(env.xLim);
ylim(env.yLim);

% SAI Map Validation

assert(isequal(size(env.SAIMap), params.gridSize), 'Incorrect SAI map dimensions.');
assert(all(isfinite(env.SAIMap(:))), 'SAI map contains invalid values.');
assert(all(env.SAIMap(:) >= params.SAIRange(1)), 'Initial SAI below minimum.');
assert(all(env.SAIMap(:) <= params.SAIRange(2)), 'SAI exceeds maximum.');
assert(isequal(env.SAIMap, env.initialSAIMap), 'Initial SAI maps do not match.');
assert(~any(env.coveredMap(:)), 'Cells incorrectly marked as covered.');

fprintf('\nSurveillance Area Importance Map\n');
fprintf('Minimum SAI: %.2f\n', min(env.SAIMap(:)));
fprintf('Maximum SAI: %.2f\n', max(env.SAIMap(:)));
fprintf('Average SAI: %.4f\n', mean(env.SAIMap(:)));
fprintf('Total SAI: %.2f\n', sum(env.SAIMap(:)));
disp('All SAI map validation tests passed.');