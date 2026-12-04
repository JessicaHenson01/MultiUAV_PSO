clear;
clc;
close all;

params = parameters();

% Test trajectory 1: Straight line
trajectory1 = [
    0, 0, 0.5;
    5, 0, 0.5;
    10, 0, 0.5
    ];

% Test trajectory 2: Moderate deviation
trajectory2 = [
    0, 0, 0.5;
    5, 5, 0.5;
    10, 0, 0.5
    ];

% Test trajectory 3: Large deviation
trajectory3 = [
    0,  0, 0.5;
    5, 10, 0.5;
    10,  0, 0.5
    ];

% Evaluate trajectories
[FEC1, EC1, D1, T1] = ...
    energyConsumption(trajectory1, params);

[FEC2, EC2, D2, T2] = ...
    energyConsumption(trajectory2, params);

[FEC3, EC3, D3, T3] = ...
    energyConsumption(trajectory3, params);

% Display results
results = table( ...
    [1; 2; 3], ...
    [D1; D2; D3], ...
    [T1; T2; T3], ...
    [EC1; EC2; EC3], ...
    [FEC1; FEC2; FEC3], ...
    'VariableNames', ...
    {'Trajectory', 'Distance', 'Time', ...
    'Energy', 'NormalizedEC'});

disp(results);

% Validation tests
assert(FEC1 < FEC2);
assert(FEC2 < FEC3);

assert(all([FEC1, FEC2, FEC3] >= 0));
assert(all([FEC1, FEC2, FEC3] <= 1));

assert(abs(D1 - 10) < 1e-10);

disp('All energy consumption validation tests passed.');

% Plot normalized energy consumption
figure;

bar([FEC1, FEC2, FEC3]);

xticklabels({'Straight', 'Moderate', 'Large'});
xlabel('Trajectory');
ylabel('Normalized Energy Consumption');
title('Energy Consumption Comparison');

grid on;