clear;
clc;
close all;

params = parameters();
rng(params.seed);

env = createEnviornment(params);

% Reference terrain height

x = 5.5;
y = 5.5;

height = terrainHeight(x, y, env);

fprintf('Reference terrain height: %.8f\n', height);

% Test 1: Above terrain

trajectory1 = [x, y, 0.8];

[AC1, V1] = aerialConstraint(trajectory1, env, params);

% Test 2: Below terrain

trajectory2 = [x, y, 0.2];

[AC2, V2] = aerialConstraint(trajectory2, env, params);

% Test 3: Exactly at terrain height

trajectory3 = [x, y, height];

[AC3, V3] = aerialConstraint(trajectory3, env, params);

% Test 4: Multiple violations

trajectory4 = [
    x, y, 0.1;
    x, y, 0.2;
    x, y, 0.8
];

[AC4, V4] = aerialConstraint(trajectory4, env, params);

% Test 5: All samples above terrain

trajectory5 = [
    x, y, 0.5;
    x, y, 0.8;
    x, y, 1.0
];

[AC5, V5] = aerialConstraint(trajectory5, env, params);

% Display results

results = table( ...
    (1:5)', ...
    [V1; V2; V3; V4; V5], ...
    [AC1; AC2; AC3; AC4; AC5], ...
    'VariableNames', ...
    {'Test', 'Violations', 'AC'});

disp(results);

% Validation

expectedViolations = [0; 1; 0; 2; 0];
expectedAC = [0; -10; 0; -20; 0];

assert(isequal(results.Violations, expectedViolations), ...
    'Aerial constraint violation count test failed.');

assert(isequal(results.AC, expectedAC), ...
    'Aerial constraint penalty test failed.');

disp('All aerial constraint validation tests passed.');

% Plot results

figure;

bar(results.AC);

xticklabels({
    'Above Terrain', ...
    'Below Terrain', ...
    'Equal Height', ...
    'Multiple Violations', ...
    'All Above Terrain'
});

xtickangle(20);

xlabel('Test Case');
ylabel('Aerial Constraint Penalty');
title('Aerial Constraint Validation');

grid on;