clear;
clc;
close all;

params = parameters();

rng(params.seed);

env = createEnviornment(params);

% Controlled test environment
env.riskMap = ones(params.gridSize);

% Test 1: Low environmental risk,
% constant altitude
trajectory1 = [
    0, 0, 0.5;
    5, 0, 0.5;
   10, 0, 0.5
];

[FRE1, R1, ER1, HAR1] = ...
    flightRisk(trajectory1, env, params);

% Test 2: Low environmental risk,
% changing altitude
trajectory2 = [
    0, 0, 0.5;
    5, 0, 1.5;
   10, 0, 0.5
];

[FRE2, R2, ER2, HAR2] = ...
    flightRisk(trajectory2, env, params);

% Test 3: High environmental risk,
% constant altitude
env.riskMap = 5 .* ones(params.gridSize);

[FRE3, R3, ER3, HAR3] = ...
    flightRisk(trajectory1, env, params);

% Test 4: High environmental risk,
% changing altitude

[FRE4, R4, ER4, HAR4] = ...
    flightRisk(trajectory2, env, params);

% Display results
results = table( ...
    (1:4)', ...
    [ER1; ER2; ER3; ER4], ...
    [HAR1; HAR2; HAR3; HAR4], ...
    [R1; R2; R3; R4], ...
    [FRE1; FRE2; FRE3; FRE4], ...
    'VariableNames', ...
    {'Trajectory', 'ER', 'HAR', ...
     'TotalRisk', 'NormalizedFRE'});

disp(results);

% Validation tests

tol = 1e-10;

assert(abs(ER1 - 4) < tol);
assert(abs(HAR1) < tol);

assert(abs(ER2 - 4) < tol);
assert(abs(HAR2 - 2) < tol);

assert(abs(ER3 - 20) < tol);
assert(abs(HAR3) < tol);

assert(abs(ER4 - 20) < tol);
assert(abs(HAR4 - 2) < tol);

assert(FRE1 < FRE2);
assert(FRE1 < FRE3);
assert(FRE3 < FRE4);

assert(all([FRE1 FRE2 FRE3 FRE4] >= 0));
assert(all([FRE1 FRE2 FRE3 FRE4] <= 1));

disp('All flight risk validation tests passed.');

% Plot results
figure;

bar([FRE1, FRE2, FRE3, FRE4]);

xticklabels({'Low ER', ...
             'Low ER + HAR', ...
             'High ER', ...
             'High ER + HAR'});

xlabel('Trajectory');
ylabel('Normalized Flight Risk');
title('Flight Risk Estimation Comparison');

grid on;