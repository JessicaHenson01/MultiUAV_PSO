clear;
clc;
close all;

params = parameters();

% Controlled constraint values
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

Fconst = zeros(numTests, 1);

% Evaluate combined constraint

for i = 1:numTests

    AC  = testCases(i, 1);
    RAC = testCases(i, 2);
    TAC = testCases(i, 3);
    OAC = testCases(i, 4);
    CRC = testCases(i, 5);
    CA  = testCases(i, 6);

    Fconst(i) = constraintFunction( ...
        AC, RAC, TAC, OAC, CRC, CA);

end

% Display results

results = array2table( ...
    [(1:numTests)', testCases, Fconst, expectedFconst], ...
    'VariableNames', ...
    {'Test', 'AC', 'RAC', 'TAC', 'OAC', ...
    'CRC', 'CA', 'Fconst', 'Expected'});

disp(results);

% Validation

assert(isequal(Fconst, expectedFconst), ...
    'Combined constraint calculation failed.');

assert(all(Fconst <= 0), ...
    'Constraint penalty must be nonpositive.');

disp('All combined constraint penalty tests passed.');

% Plot results

figure;

bar(testCases, 'stacked');

xlabel('Test Case');
ylabel('Combined Constraint Penalty');
title('Combined Constraint Validation');

legend('AC', 'RAC', 'TAC', 'OAC', 'CRC', 'CA', ...
    'Location', 'best');

grid on;