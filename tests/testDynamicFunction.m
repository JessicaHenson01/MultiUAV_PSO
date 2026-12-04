clear;
clc;
close all;

params = parameters();
rng(params.seed);

env = createEnviornment(params);

% Define baseline trajectory

trajectory = [
     0.5, 0.5, 0.5;
     5.5, 0.5, 0.5;
    10.5, 0.5, 0.5
];

% Controlled environment
env.riskMap = ones(params.gridSize);
env.SAIMap = 10 .* ones(params.gridSize);

% Calculate baseline objective function

Fobj = objectiveFunction(trajectory, env, params);

fprintf('Baseline objective: %.8f\n', Fobj);

% Define constraint test cases
% Columns: AC, RAC, TAC, OAC, CRC, CA

testCases = [
      0,   0,   0,   0,   0,   0;
    -10,   0,   0,   0,   0,   0;
      0, -10, -10,   0,   0,   0;
    -20,   0, -10,   0,   0,   0;
    -10, -10, -10, -10, -10, -10;
    -20, -10, -20, -10, -20, -20
];

expectedFconst = [0; -10; -20; -30; -60; -100];

numTests = size(testCases, 1);

Fdyn = zeros(numTests, 1);
Fconst = zeros(numTests, 1);

% Evaluate dynamic function

for i = 1:numTests

    AC  = testCases(i, 1);
    RAC = testCases(i, 2);
    TAC = testCases(i, 3);
    OAC = testCases(i, 4);
    CRC = testCases(i, 5);
    CA  = testCases(i, 6);

    Fconst(i) = constraintFunction( ...
        AC, RAC, TAC, OAC, CRC, CA);

    Fdyn(i) = dynamicFunction( ...
        trajectory, env, params, ...
        AC, RAC, TAC, OAC, CRC, CA);

end

% Expected dynamic fitness

expectedFdyn = Fobj + expectedFconst;

% Display results

results = table( ...
    (1:numTests)', ...
    repmat(Fobj, numTests, 1), ...
    Fconst, ...
    Fdyn, ...
    expectedFdyn, ...
    'VariableNames', ...
    {'Test', 'Fobj', 'Fconst', 'Fdyn', 'Expected'});

disp(results);

% Validation

tol = 1e-10;

assert(abs(Fobj - 0.64956) < 1e-5, ...
    'Baseline objective value is incorrect.');

assert(all(abs(Fconst - expectedFconst) < tol), ...
    'Combined constraint calculation failed.');

assert(all(abs(Fdyn - expectedFdyn) < tol), ...
    'Dynamic fitness calculation failed.');

% No violations should preserve the objective value
assert(abs(Fdyn(1) - Fobj) < tol);

% Increasing penalties should decrease fitness
assert(all(diff(Fdyn) < 0));

disp('All dynamic function validation tests passed.');

% Plot results

figure;

bar(Fdyn);

xticklabels({
    'No Violations', ...
    '1 Violation', ...
    '2 Violations', ...
    '3 Violations', ...
    '6 Violations', ...
    '10 Violations'
});

xtickangle(20);

xlabel('Test Case');
ylabel('Dynamic Fitness');
title('Dynamic Fitness Function Validation');

yline(0, '--');

grid on;