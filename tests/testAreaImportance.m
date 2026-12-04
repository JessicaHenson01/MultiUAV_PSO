clear;
clc;
close all;

params = parameters();

rng(params.seed);

env = createEnviornment(params);

% Test trajectory
trajectory = [
    5.5, 5.5, 0.5;
    8.5, 5.5, 0.5;
    11.5, 5.5, 0.5
    ];

% Test 1: Low importance

env.SAIMap = 4 .* ones(params.gridSize);

[FSAI1, SAI1] = ...
    areaImportance(trajectory, env, params);

% Test 2: Medium importance

env.SAIMap = 7 .* ones(params.gridSize);

[FSAI2, SAI2] = ...
    areaImportance(trajectory, env, params);

% Test 3: High importance

env.SAIMap = 10 .* ones(params.gridSize);

[FSAI3, SAI3] = ...
    areaImportance(trajectory, env, params);

% Test 4: Previously covered area

env.SAIMap = zeros(params.gridSize);

[FSAI4, SAI4] = ...
    areaImportance(trajectory, env, params);

% Display Results

results = table( ...
    (1:4)', ...
    [SAI1; SAI2; SAI3; SAI4], ...
    [FSAI1; FSAI2; FSAI3; FSAI4], ...
    'VariableNames', ...
    {'Trajectory', 'TotalSAI', 'NormalizedSAI'});

disp(results);

% Validation

tol = 1e-10;

assert(abs(FSAI1 - 0.4) < tol);
assert(abs(FSAI2 - 0.7) < tol);
assert(abs(FSAI3 - 1.0) < tol);
assert(abs(FSAI4 - 0.0) < tol);

assert(FSAI1 < FSAI2);
assert(FSAI2 < FSAI3);

assert(all([FSAI1 FSAI2 FSAI3 FSAI4] >= 0));
assert(all([FSAI1 FSAI2 FSAI3 FSAI4] <= 1));

disp('All SAI validation tests passed.');

% Plot Results

figure;

bar([FSAI1, FSAI2, FSAI3, FSAI4]);

xticklabels({'Low SAI', ...
    'Medium SAI', ...
    'High SAI', ...
    'Covered'});

xlabel('Area Priority');
ylabel('Normalized SAI');

title('Surveillance Area Importance Comparison');

ylim([0, 1.1]);

grid on;