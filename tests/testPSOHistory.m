clear;
clc;
close all;

params = parameters();

params.numParticles = 32;
params.maxIterations = 100;

rng(params.seed);

% Benchmark fitness function

fitnessFcn = @(x) peaks(x(1), x(2));

lowerBound = [-3 -3];
upperBound = [3 3];

% Run conventional PSO

[gbest, gbestFitness, history] = pso( ...
    fitnessFcn, lowerBound, upperBound, ...
    params, params.standard);

% Extract fitness histories

bestFitness = history.bestFitness(:);
iterationBest = history.iterationBestFitness(:);
avgFitness = history.avgFitness(:);
minFitness = history.minFitness(:);

% Validate fitness histories

tol = 1e-10;

% Minimum <= Average <= Current maximum
assert(all(minFitness <= avgFitness + tol), ...
    'Minimum exceeds average fitness.');

assert(all(avgFitness <= iterationBest + tol), ...
    'Average exceeds maximum fitness.');

% Global best >= Current maximum
assert(all(iterationBest <= bestFitness + tol), ...
    'Iteration best exceeds global best.');

% Global best should never decrease
assert(all(diff(bestFitness) >= -tol), ...
    'Global best fitness decreased.');

% Confirm histories are not identical
assert(any(abs(bestFitness - avgFitness) > tol));
assert(any(abs(bestFitness - minFitness) > tol));

% Confirm final global best matches returned fitness
assert(abs(bestFitness(end) - gbestFitness) < tol);

% Display results

fprintf('Best x: %.8f\n', gbest(1));
fprintf('Best y: %.8f\n', gbest(2));
fprintf('Best fitness: %.10f\n', gbestFitness);

results = table( ...
    (1:length(bestFitness))', ...
    minFitness, ...
    avgFitness, ...
    iterationBest, ...
    bestFitness, ...
    'VariableNames', ...
    {'Iteration', 'Minimum', 'Average', ...
    'IterationBest', 'GlobalBest'});

disp(results([1:5, end-4:end], :));

disp('All PSO history validation tests passed.');

% Plot fitness histories

figure;

plot(bestFitness, 'LineWidth', 2);
hold on;

plot(iterationBest, '--', 'LineWidth', 1.5);
plot(avgFitness, 'LineWidth', 1.5);
plot(minFitness, 'LineWidth', 1.5);

xlabel('Iteration');
ylabel('Fitness');

title('PSO Population Fitness History');

legend('Global Best', ...
    'Iteration Best', ...
    'Average', ...
    'Minimum', ...
    'Location', 'best');

grid on;