clear;
clc;
close all;

params = parameters();
rng(params.seed);

env = createEnviornment(params);

% Test 1: All coordinates within bounds

trajectory1 = [
    2,  2, 0.5;
    5,  5, 0.8;
    10, 10, 1.0
    ];

[OAC1, V1] = operationalAreaConstraint( ...
    trajectory1, env, params);

% Test 2: One invalid X coordinate

trajectory2 = [
    2,  2, 0.5;
    -1,  5, 0.8;
    10, 10, 1.0
    ];

[OAC2, V2] = operationalAreaConstraint( ...
    trajectory2, env, params);

% Test 3: Two invalid coordinate rows

trajectory3 = [
    2,  2, 0.5;
    21,  5, 0.8;
    10, 22, 1.0
    ];

[OAC3, V3] = operationalAreaConstraint( ...
    trajectory3, env, params);

% Test 4: Invalid altitude

trajectory4 = [
    2,  2, 0.5;
    5,  5, 2.0;
    10, 10, 1.0
    ];

[OAC4, V4] = operationalAreaConstraint( ...
    trajectory4, env, params);

% Test 5: Exact boundary coordinates

trajectory5 = [
    0,  0, 0;
    20, 20, 1.5
    ];

[OAC5, V5] = operationalAreaConstraint( ...
    trajectory5, env, params);

% Display Results

results = table( ...
    (1:5)', ...
    [V1; V2; V3; V4; V5], ...
    [OAC1; OAC2; OAC3; OAC4; OAC5], ...
    'VariableNames', ...
    {'Test', 'Violations', 'OAC'});

disp(results);

% Validation

assert(OAC1 == 0);
assert(OAC2 == params.penalty);
assert(OAC3 == 2 * params.penalty);
assert(OAC4 == params.penalty);
assert(OAC5 == 0);

assert(isequal([V1 V2 V3 V4 V5], ...
    [0 1 2 1 0]));

disp('All operational area constraint tests passed.');