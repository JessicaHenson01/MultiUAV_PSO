clear;
clc;
close all;

params = parameters();

rng(params.seed);

env = createEnviornment(params);

row = 50;
col = 75;

x = env.X(row,col);
y = env.Y(row,col);

expectedHeight = env.Z(row,col);
actualHeight = terrainHeight(x, y, env);

fprintf('Expected height: %.8f\n', expectedHeight);
fprintf('Actual height:   %.8f\n', actualHeight);

assert(abs(expectedHeight - actualHeight) < 1e-10, 'Terrain interpolation failed.');


xTest = [2.5; 5.5; 10.5; 15.5];
yTest = [2.5; 5.5; 10.5; 15.5];

heights = terrainHeight(xTest, yTest, env);

results = table(xTest, yTest, heights, ...
    'VariableNames', {'X', 'Y', 'TerrainHeight'});

disp(results);

assert(all(isfinite(heights)));
assert(all(heights >= 0));
assert(all(heights <= params.maxTerrainHeight));

disp('All terrain interpolation tests passed.');

%% Boundary tests

xBoundary = [0; 0; 20; 20];
yBoundary = [0; 20; 0; 20];

boundaryHeights = terrainHeight( ...
    xBoundary, yBoundary, env);

assert(all(isfinite(boundaryHeights)), ...
    'Boundary interpolation failed.');

assert(all(boundaryHeights >= 0), ...
    'Invalid boundary terrain height.');

%% Out-of-bounds test

outsideHeight = terrainHeight(-1, 10, env);

assert(isnan(outsideHeight), ...
    'Expected NaN for out-of-bounds coordinates.');

%% Vectorized interpolation test

vectorHeights = terrainHeight(xTest, yTest, env);

for i = 1:length(xTest)

    scalarHeight = terrainHeight( ...
        xTest(i), yTest(i), env);

    assert(abs(vectorHeights(i) - scalarHeight) < 1e-10);

end

disp('All additional interpolation tests passed.');