clear;
clc;
close all;

% Load project parameters
params = parameters();

% Define test fitness function
fitnessFcn = @(x) -sum(x.^2);

% Define search space
lowerBound = [-5, -5];
upperBound = [5, 5];

% Test conventional PSO
rng(params.seed);

[gbestStandard, fitnessStandard, historyStandard] = ...
    pso(fitnessFcn, lowerBound, upperBound, params, params.standard);

% Test modified PSO
rng(params.seed);

[gbestModified, fitnessModified, historyModified] = ...
    pso(fitnessFcn, lowerBound, upperBound, params, params.modified);

% Display conventional PSO results
fprintf('\nConventional PSO\n');
fprintf('Best x: %.8f\n', gbestStandard(1));
fprintf('Best y: %.8f\n', gbestStandard(2));
fprintf('Best fitness: %.8f\n', fitnessStandard);

% Display modified PSO results
fprintf('\nModified PSO\n');
fprintf('Best x: %.8f\n', gbestModified(1));
fprintf('Best y: %.8f\n', gbestModified(2));
fprintf('Best fitness: %.8f\n', fitnessModified);

% Plot convergence
figure;

plot(historyStandard.bestFitness, 'LineWidth', 1.5);

hold on;

plot(historyModified.bestFitness, 'LineWidth', 1.5);

xlabel('Iteration');
ylabel('Best Fitness');

title('Conventional PSO vs Modified PSO');

legend('Conventional PSO', 'Modified PSO', 'Location', 'best');

grid on;

% Check solution bounds
assert(all(gbestStandard >= lowerBound));
assert(all(gbestStandard <= upperBound));

assert(all(gbestModified >= lowerBound));
assert(all(gbestModified <= upperBound));

% Check convergence history
assert(all(diff(historyStandard.bestFitness) >= 0));
assert(all(diff(historyModified.bestFitness) >= 0));

% Check conventional PSO solution accuracy
assert(abs(fitnessStandard) < 1e-3, ...
    'Conventional PSO did not converge sufficiently.');

% Check modified PSO solution accuracy
assert(abs(fitnessModified) < 1e-3, ...
    'Modified PSO did not converge sufficiently.');

disp('All PSO validation tests passed.');