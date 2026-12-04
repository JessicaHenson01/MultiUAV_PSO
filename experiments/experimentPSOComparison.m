% Compare conventional and modified PSO on a standalone Peaks benchmark
clear; clc; close all;

params = parameters();
params.numParticles = 32;
params.maxIterations = 100;
seeds = 0:9;
numRuns = numel(seeds);

fitnessFcn = @(x) peaks(x(1), x(2));
lowerBound = [-3, -3];
upperBound = [ 3,  3];
configs = {params.standard, params.modified};
algorithmNames = {'Conventional PSO', 'Modified PSO'};
targetFitness = 8.0;

finalFitness = zeros(numRuns, 2);
runtime = zeros(numRuns, 2);
bestX = zeros(numRuns, 2);
bestY = zeros(numRuns, 2);
firstHit = nan(numRuns, 2);
curves = cell(numRuns, 2);
tol = 1e-8;

for r = 1:numRuns
    for a = 1:2
        rng(seeds(r), 'twister');
        timer = tic;
        [gbest, gbestFitness, history] = pso( ...
            fitnessFcn, lowerBound, upperBound, params, configs{a});
        runtime(r,a) = toc(timer);

        h = history.bestFitness(:);
        assert(~isempty(h) && all(isfinite(h)), ...
            'Invalid convergence history.');
        assert(all(diff(h) >= -tol), ...
            'Best-so-far fitness should not decrease.');
        assert(abs(h(end) - gbestFitness) <= tol, ...
            'Last recorded fitness does not match gbestFitness.');
        assert(abs(fitnessFcn(gbest) - gbestFitness) <= tol, ...
            'Returned position and fitness do not match.');
        assert(all(gbest(:) >= lowerBound(:) - tol) && ...
               all(gbest(:) <= upperBound(:) + tol), ...
            'Returned point is outside the benchmark bounds.');

        curves{r,a} = h;
        finalFitness(r,a) = gbestFitness;
        bestX(r,a) = gbest(1);
        bestY(r,a) = gbest(2);
        hit = find(h >= targetFitness, 1, 'first');
        if ~isempty(hit)
            firstHit(r,a) = hit;
        end
    end
end

nSamples = numel(curves{1,1});
assert(all(cellfun(@numel, curves) == nSamples, 'all'), 'Convergence histories have different lengths.');
if nSamples == params.maxIterations + 1
    iteration = (0:nSamples-1)';
    firstHit = firstHit - 1;
    iterationLabel = 'Iteration';
elseif nSamples == params.maxIterations
    iteration = (1:nSamples)';
    iterationLabel = 'Iteration';
else
    iteration = (1:nSamples)';
    iterationLabel = 'Recorded history sample';
end

standardHistory = cat(2, curves{:,1});
modifiedHistory = cat(2, curves{:,2});
meanStandard = mean(standardHistory, 2);
meanModified = mean(modifiedHistory, 2);

% Per-seed results
runResults = table(seeds(:), finalFitness(:,1), finalFitness(:,2), ...
    finalFitness(:,2)-finalFitness(:,1), runtime(:,1), runtime(:,2), ...
    firstHit(:,1), firstHit(:,2), ...
    'VariableNames', {'Seed','StandardFitness','ModifiedFitness', ...
    'ModifiedMinusStandard','StandardSeconds','ModifiedSeconds', ...
    'StandardFirstHit','ModifiedFirstHit'});
disp(runResults);

% Summary
summary = table(algorithmNames(:), mean(finalFitness,1)', ...
    std(finalFitness,0,1)', max(finalFitness,[],1)', ...
    mean(runtime,1)', sum(isfinite(firstHit),1)', ...
    median(firstHit,1,'omitnan')', ...
    'VariableNames', {'Algorithm','MeanFinalFitness','StdFinalFitness', ...
    'BestFitness','MeanSeconds','TargetHits','MedianFirstHit'});
disp(summary);

fprintf('Modified wins: %d of %d\n', ...
    nnz(finalFitness(:,2)-finalFitness(:,1) > tol), numRuns);
fprintf('Conventional wins: %d of %d\n', ...
    nnz(finalFitness(:,1)-finalFitness(:,2) > tol), numRuns);
fprintf('Ties (within %.1e): %d\n', tol, ...
    nnz(abs(finalFitness(:,2)-finalFitness(:,1)) <= tol));
fprintf('All PSO benchmark consistency checks passed.\n');

% Plot 1: Mean best-so-far fitness
figure;
plot(iteration, meanStandard, 'LineWidth', 2);
hold on;
plot(iteration, meanModified, 'LineWidth', 2);
xlabel(iterationLabel);
ylabel('Mean best-so-far fitness');
title('Conventional vs Modified PSO - Peaks Benchmark');
legend(algorithmNames, 'Location', 'best');
grid on;

% Plot 2: Final fitness by seed
figure;
plot(seeds, finalFitness(:,1), '-o', 'LineWidth', 1.5);
hold on;
plot(seeds, finalFitness(:,2), '-s', 'LineWidth', 1.5);
xlabel('Random seed');
ylabel('Final best fitness');
title('Final Fitness Across Random Seeds');
legend(algorithmNames, 'Location', 'best');
grid on;

% Plot 3: Final fitness mean and standard deviation
figure;
bar(1:2, mean(finalFitness,1));
hold on;
errorbar(1:2, mean(finalFitness,1), std(finalFitness,0,1), ...
    'k.', 'LineWidth', 1.5);
xticks(1:2);
xticklabels(algorithmNames);
ylabel('Final best fitness (mean +/- SD)');
title('PSO Final Fitness Comparison');
grid on;

projectRoot = fileparts(fileparts(mfilename('fullpath')));
experimentOutputDir = fullfile(projectRoot, ...
    'results', 'final', 'E01_PSOComparison');

if ~exist(experimentOutputDir, 'dir')
    mkdir(experimentOutputDir);
end

writetable(runResults, fullfile(experimentOutputDir, 'psoBenchmarkRuns.csv'));
writetable(summary, fullfile(experimentOutputDir, 'psoBenchmarkSummary.csv'));
save(fullfile(experimentOutputDir, 'psoBenchmarkResults.mat'), 'params', 'seeds', 'algorithmNames', ...
    'targetFitness', 'iteration', 'standardHistory', 'modifiedHistory', ...
    'meanStandard', 'meanModified', 'finalFitness', 'runtime', ...
    'bestX', 'bestY', 'firstHit', 'runResults', 'summary');
