% Standalone Peaks benchmark: population size and PSO coefficients
clear; clc; close all;

params = parameters();
params.maxIterations = 100;
particleCounts = [32 64 128 150 256 512];
seeds = 0:9;
configs = {params.standard, params.modified};
algorithmNames = {'Conventional PSO', 'Modified PSO'};
fitnessFcn = @(x) peaks(x(1), x(2));
lowerBound = [-3 -3];
upperBound = [3 3];
targetFitness = 8.0;
referenceFitness = 8.10621358944; % approximate Peaks maximum

tol = 1e-8;
nP = numel(particleCounts);
nR = numel(seeds);
nA = numel(configs);

% Dimensions: seed x population x algorithm.
finalFitness = nan(nR,nP,nA);
runtime = nan(nR,nP,nA);
firstHit = nan(nR,nP,nA);
evaluations = nan(nR,nP,nA);
bestX = nan(nR,nP,nA);
bestY = nan(nR,nP,nA);
curves = cell(nR,nP,nA);

% Warm up MATLAB (not included in the measured runs)
warmParams = params;
warmParams.numParticles = particleCounts(1);
rng(0,'twister');
for a = 1:nA
    runBenchmark(fitnessFcn,lowerBound,upperBound,warmParams,configs{a});
end

% Run the paired experiments
for p = 1:nP
    params.numParticles = particleCounts(p);
    fprintf('\nPopulation: %d particles\n', params.numParticles);
    for r = 1:nR
        order = 1:nA;
        if mod(r+p,2) == 0
            order = fliplr(order);
        end
        for a = order
            rng(seeds(r),'twister');
            [gbest,f,h,nEval,elapsed] = runBenchmark( ...
                fitnessFcn,lowerBound,upperBound,params,configs{a});
            h = h(:);
            assert(~isempty(h) && all(isfinite(h)), 'Invalid history.');
            assert(all(diff(h) >= -tol), 'Best-so-far fitness decreased.');
            assert(abs(h(end)-f) <= tol, 'History/final fitness mismatch.');
            assert(abs(fitnessFcn(gbest)-f) <= tol, 'Position/fitness mismatch.');
            assert(all(gbest(:)>=lowerBound(:)-tol) && ...
                   all(gbest(:)<=upperBound(:)+tol), 'Point outside bounds.');
            assert(nEval > 0, 'No objective evaluations recorded.');
            curves{r,p,a} = h;
            finalFitness(r,p,a) = f;
            runtime(r,p,a) = elapsed;
            evaluations(r,p,a) = nEval;
            bestX(r,p,a) = gbest(1);
            bestY(r,p,a) = gbest(2);
            hit = find(h>=targetFitness,1,'first');
            if ~isempty(hit)
                firstHit(r,p,a) = hit;
            end
        end
    end
end

% Align convergence histories
nSamples = numel(curves{1,1,1});
assert(all(cellfun(@numel,curves)==nSamples,'all'), 'History lengths differ.');
if nSamples == params.maxIterations+1
    iteration = (0:nSamples-1)';
    firstHit = firstHit-1;
    iterationLabel = 'Iteration';
elseif nSamples == params.maxIterations
    iteration = (1:nSamples)';
    iterationLabel = 'Iteration';
else
    iteration = (1:nSamples)';
    iterationLabel = 'Recorded history sample';
end
meanHistory = nan(nSamples,nP,nA);
for p = 1:nP
    for a = 1:nA
        h = cat(2,curves{:,p,a});
        meanHistory(:,p,a) = mean(h,2);
    end
end

% Per-run and summary results
[R,P,A] = ndgrid(1:nR,1:nP,1:nA);
seedColumn = reshape(seeds(R(:)),[],1);
populationColumn = reshape(particleCounts(P(:)),[],1);
nameColumn = reshape(algorithmNames(A(:)),[],1);
runResults = table(seedColumn,populationColumn,nameColumn, ...
    finalFitness(:),runtime(:),evaluations(:),firstHit(:),bestX(:),bestY(:), ...
    'VariableNames',{'Seed','Particles','Algorithm','FinalFitness', ...
    'Seconds','FitnessEvaluations','FirstHit','BestX','BestY'});

meanFinal = reshape(mean(finalFitness,1),nP,nA);
stdFinal = reshape(std(finalFitness,0,1),nP,nA);
medianTime = reshape(median(runtime,1),nP,nA);
meanTime = reshape(mean(runtime,1),nP,nA);
meanEvaluations = reshape(mean(evaluations,1),nP,nA);
hits = reshape(sum(isfinite(firstHit),1),nP,nA);
medianHit = reshape(median(firstHit,1,'omitnan'),nP,nA);
meanGap = reshape(mean(max(0,referenceFitness-finalFitness),1),nP,nA);
[P,A] = ndgrid(1:nP,1:nA);
summary = table(reshape(particleCounts(P(:)),[],1), ...
    reshape(algorithmNames(A(:)),[],1),meanFinal(:),stdFinal(:), ...
    meanTime(:),medianTime(:),meanEvaluations(:),hits(:),medianHit(:),meanGap(:), ...
    'VariableNames',{'Particles','Algorithm','MeanFinalFitness','StdFinalFitness', ...
    'MeanSeconds','MedianSeconds','MeanFitnessEvaluations','TargetHits', ...
    'MedianFirstHit','MeanOptimalityGap'});
format long g;
disp(summary);
fprintf('Completed %d optimization runs. All consistency checks passed.\n',nP*nR*nA);

% Figure 1: Mean convergence by population
figure;
tiledlayout(1,2,'TileSpacing','compact');
for a = 1:nA
    nexttile; hold on;
    for p = 1:nP
        plot(iteration,meanHistory(:,p,a),'LineWidth',1.5);
    end
    xlabel(iterationLabel); ylabel('Mean best-so-far fitness');
    title(algorithmNames{a}); grid on;
    legend(compose('%d particles',particleCounts),'Location','best');
end
sgtitle('Particle Population Comparison - Peaks Benchmark');

% Figure 2: Final fitness vs. population
figure; hold on;
for a = 1:nA
    errorbar(particleCounts,meanFinal(:,a),stdFinal(:,a),'-o','LineWidth',1.5);
end
xlabel('Number of particles'); ylabel('Final best fitness (mean +/- SD)');
title('Final Fitness vs Particle Population'); legend(algorithmNames,'Location','best'); grid on;

% Figure 3: Runtime vs. population
figure; hold on;
for a = 1:nA
    plot(particleCounts,1000*medianTime(:,a),'-o','LineWidth',1.5);
end
xlabel('Number of particles'); ylabel('Median runtime (ms)');
title('Runtime vs Particle Population'); legend(algorithmNames,'Location','best'); grid on;

% Figure 4: Accuracy vs. actual total objective evaluations
figure; hold on;
for a = 1:nA
    loglog(meanEvaluations(:,a),max(meanGap(:,a),1e-12),'-o','LineWidth',1.5);
end
xlabel('Mean objective evaluations per run'); ylabel('Mean optimality gap (floor 10^{-12})');
title('Accuracy vs Computational Budget'); legend(algorithmNames,'Location','best'); grid on;
set(gca,'XScale','log','YScale','log');



projectRoot = fileparts(fileparts(mfilename('fullpath')));
experimentOutputDir = fullfile(projectRoot, ...
    'results', 'final', 'E02_ParticlePopulation');

if ~exist(experimentOutputDir, 'dir')
    mkdir(experimentOutputDir);
end

writetable(runResults,fullfile(experimentOutputDir, 'particlePopulationRuns.csv'));
writetable(summary,fullfile(experimentOutputDir, 'particlePopulationSummary.csv'));
save(fullfile(experimentOutputDir, 'particlePopulationResults.mat'),'params','particleCounts','seeds', ...
    'configs','algorithmNames','targetFitness','referenceFitness','iteration', ...
    'meanHistory','curves','finalFitness','runtime','evaluations','firstHit', ...
    'bestX','bestY','runResults','summary');

% Local helper: count calls to the objective during PSO only
function [gbest,f,h,nEval,elapsed] = runBenchmark(fun,lb,ub,params,config)
    nEval = 0;
    timer = tic;
    [gbest,f,history] = pso(@countedFitness,lb,ub,params,config);
    elapsed = toc(timer);
    h = history.bestFitness;
    function value = countedFitness(x)
        nEval = nEval+1;
        value = fun(x);
    end
end
