clear;
clc;
close all;

params = parameters();

rng(params.seed);

env = createEnviornment(params);

% Define test trajectories

% Straight trajectory
trajectory1 = [
     0.5, 0.5, 0.5;
     5.5, 0.5, 0.5;
    10.5, 0.5, 0.5
];

% Longer trajectory
trajectory2 = [
     0.5, 0.5, 0.5;
     5.5, 5.5, 0.5;
    10.5, 0.5, 0.5
];

% Test 1: Straight path, low risk, high SAI

env.riskMap = ones(params.gridSize);
env.SAIMap = 10 .* ones(params.gridSize);

[Fobj1, EC1, FRE1, SAI1] = ...
    objectiveFunction(trajectory1, env, params);

% Test 2: Longer path, low risk, high SAI

[Fobj2, EC2, FRE2, SAI2] = ...
    objectiveFunction(trajectory2, env, params);

% Test 3: Straight path, high risk, high SAI

env.riskMap = 5 .* ones(params.gridSize);

[Fobj3, EC3, FRE3, SAI3] = ...
    objectiveFunction(trajectory1, env, params);

% Test 4: Straight path, low risk, low SAI

env.riskMap = ones(params.gridSize);
env.SAIMap = 4 .* ones(params.gridSize);

[Fobj4, EC4, FRE4, SAI4] = ...
    objectiveFunction(trajectory1, env, params);

% Test 5: Previously covered area

env.SAIMap = zeros(params.gridSize);

[Fobj5, EC5, FRE5, SAI5] = ...
    objectiveFunction(trajectory1, env, params);

% Display Results

results = table( ...
    (1:5)', ...
    [EC1; EC2; EC3; EC4; EC5], ...
    [FRE1; FRE2; FRE3; FRE4; FRE5], ...
    [SAI1; SAI2; SAI3; SAI4; SAI5], ...
    [Fobj1; Fobj2; Fobj3; Fobj4; Fobj5], ...
    'VariableNames', ...
    {'Test', 'FEC', 'FFRE', 'FSAI', 'Fobj'});

disp(results);

% Validation

tol = 1e-10;

% Shorter paths should be preferred
assert(Fobj1 > Fobj2, ...
    'Energy consumption test failed.');

% Lower risk should be preferred
assert(Fobj1 > Fobj3, ...
    'Flight risk test failed.');

% Higher SAI should be preferred
assert(Fobj1 > Fobj4, ...
    'Area importance test failed.');

% Uncovered areas should be preferred
assert(Fobj4 > Fobj5, ...
    'Previously covered area test failed.');

% Verify Equation 4
expectedFobj = ...
    -params.w1 .* results.FEC ...
    -params.w2 .* results.FFRE ...
    +params.w3 .* results.FSAI;

assert(all(abs(results.Fobj - expectedFobj) < tol), ...
    'Objective function calculation failed.');

disp('All objective function validation tests passed.');

% Plot Results

figure;

bar(results.Fobj);

xticklabels({'Baseline', ...
             'Long Path', ...
             'High Risk', ...
             'Low SAI', ...
             'Covered'});

xlabel('Test Case');
ylabel('Objective Value');
title('Combined Objective Function Comparison');

yline(0, '--');

grid on;