% Controlled weight sensitivity on fixed inputs; no trajectory optimization.
clear; clc; close all;
params = parameters(); rng(params.seed);
params.w1 = 1; params.w2 = 1;
env = createEnviornment(params);
trajectory = [0.5 0.5 0.5; 5.5 0.5 0.5; 10.5 0.5 0.5];
env.riskMap = ones(params.gridSize);
weights = (1:6)';
levels = [0 4 7 10];
labels = {'Covered (0)','Low (4)','Medium (7)','High (10)'};
n = numel(weights); m = numel(levels);
FEC = zeros(n,m); FFRE = FEC; FSAI = FEC; Fobj = FEC;

for j = 1:m
    env.SAIMap = levels(j) .* ones(params.gridSize);
    for i = 1:n
        params.w3 = weights(i);
        [Fobj(i,j), FEC(i,j), FFRE(i,j), FSAI(i,j)] = ...
            objectiveFunction(trajectory, env, params);
    end
end

ECContribution = -params.w1 .* FEC;
FREContribution = -params.w2 .* FFRE;
SAIContribution = weights .* FSAI;
expected = ECContribution + FREContribution + SAIContribution;
tol = 1e-10;
assert(all(isfinite([FEC(:); FFRE(:); FSAI(:); Fobj(:)])));
assert(all(abs(Fobj(:) - expected(:)) < tol));
assert(all(abs(FSAI - repmat(levels/10,n,1)) < tol,'all'));
assert(all(abs(FEC - FEC(1,1)) < tol,'all'));
assert(all(abs(FFRE - FFRE(1,1)) < tol,'all'));
assert(all(abs(diff(Fobj,1,1) - FSAI(1:end-1,:)) < tol,'all'));

Weight = repmat(weights,m,1);
SAILevel = repelem(levels(:),n);
results = table(Weight, SAILevel, FEC(:), FFRE(:), FSAI(:), ...
    ECContribution(:), FREContribution(:), SAIContribution(:), Fobj(:), ...
    'VariableNames', {'Weight','SAILevel','FEC','FFRE','FSAI', ...
    'ECContribution','FREContribution','SAIContribution','Fobj'});
disp(results);

%% Configure output directory

projectRoot = fileparts(fileparts(mfilename('fullpath')));
experimentOutputDir = fullfile(projectRoot, ...
    'results', 'final', 'E04_SAIWeights');

if ~exist(experimentOutputDir, 'dir')
    mkdir(experimentOutputDir);
end

writetable(results,fullfile(experimentOutputDir, 'saiWeightResults.csv'));
save(fullfile(experimentOutputDir, 'saiWeightResults.mat'),'results','weights','levels','Fobj','FEC','FFRE','FSAI');

figure('Name','SAI weight sensitivity');
plot(weights,Fobj,'o-','LineWidth',1.5);
xlabel('SAI weight w_3'); ylabel('Objective value'); xticks(weights);
legend(labels,'Location','best'); grid on;
title('SAI weight sensitivity: fixed inputs');

figure('Name','Weighted contributions for high SAI');
bar(weights,[ECContribution(:,end),FREContribution(:,end),SAIContribution(:,end)]);
hold on; plot(weights,Fobj(:,end),'ko-','LineWidth',1.5,'MarkerFaceColor','w');
xlabel('SAI weight w_3'); ylabel('Contribution / objective'); xticks(weights);
yline(0,'--','HandleVisibility','off');
legend('-w_1 EC','-w_2 FRE','+w_3 SAI','Total objective','Location','best');
grid on; title('Weighted contributions: fixed high-SAI input');

fprintf('All fixed-input SAI weight checks passed.\n');
