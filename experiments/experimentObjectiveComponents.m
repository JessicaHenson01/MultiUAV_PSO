% Controlled objective-component evaluation; not PSO convergence.
clear; clc; close all;
params = parameters();
rng(params.seed);
params.w1 = 1; params.w2 = 1; params.w3 = 1;
env = createEnviornment(params);

straight = [0.5 0.5 0.5; 5.5 0.5 0.5; 10.5 0.5 0.5];
longer = [0.5 0.5 0.5; 5.5 5.5 0.5; 10.5 0.5 0.5];
caseNames = {'Baseline'; 'Long path'; 'High risk'; 'Low SAI'; 'Medium SAI'; 'Covered'};
trajectories = {straight; longer; straight; straight; straight; straight};
riskLevels = [1; 1; 5; 1; 1; 1];
saiLevels = [10; 10; 10; 4; 7; 0];
n = numel(caseNames);
FEC = zeros(n,1); FFRE = FEC; FSAI = FEC; Fobj = FEC;

for i = 1:n
    env.riskMap = riskLevels(i) .* ones(params.gridSize);
    env.SAIMap = saiLevels(i) .* ones(params.gridSize);
    [Fobj(i), FEC(i), FFRE(i), FSAI(i)] = ...
        objectiveFunction(trajectories{i}, env, params);
end

ECContribution = -params.w1 .* FEC;
FREContribution = -params.w2 .* FFRE;
SAIContribution = params.w3 .* FSAI;
expected = ECContribution + FREContribution + SAIContribution;
tol = 1e-10;
assert(all(isfinite([Fobj; FEC; FFRE; FSAI])));
assert(all(abs(Fobj - expected) < tol));
assert(all(abs(FSAI - saiLevels/10) < tol));
assert(FEC(2) > FEC(1));
assert(FFRE(3) > FFRE(1));
assert(Fobj(1) > Fobj(2) && Fobj(1) > Fobj(3));
assert(Fobj(1) > Fobj(5) && Fobj(5) > Fobj(4) && Fobj(4) > Fobj(6));

results = table(caseNames, riskLevels, saiLevels, FEC, FFRE, FSAI, ...
    ECContribution, FREContribution, SAIContribution, Fobj, ...
    'VariableNames', {'Case','RiskLevel','SAILevel','FEC','FFRE','FSAI', ...
    'ECContribution','FREContribution','SAIContribution','Fobj'});
disp(results);

% Configure output directory

projectRoot = fileparts(fileparts(mfilename('fullpath')));
experimentOutputDir = fullfile(projectRoot, ...
    'results', 'final', 'E03_ObjectiveComponents');

if ~exist(experimentOutputDir, 'dir')
    mkdir(experimentOutputDir);
end

writetable(results, fullfile(experimentOutputDir, 'objectiveComponentResults.csv'));
save(fullfile(experimentOutputDir, 'objectiveComponentResults.mat'),'results','params');

figure('Name','Normalized objective components');
bar([FEC, FFRE, FSAI]);
xticks(1:n); xticklabels(caseNames); xtickangle(20);
ylabel('Normalized component'); ylim([0 1.05]);
legend('EC','FRE','SAI','Location','best'); grid on;
title('Objective components: fixed scenarios');

figure('Name','Signed objective contributions');
bar([ECContribution, FREContribution, SAIContribution]);
hold on; plot(1:n,Fobj,'ko-','LineWidth',1.5,'MarkerFaceColor','w');
xticks(1:n); xticklabels(caseNames); xtickangle(20);
yline(0,'--','HandleVisibility','off'); ylabel('Contribution / objective');
legend('-w_1 EC','-w_2 FRE','+w_3 SAI','Total objective','Location','best');
grid on; title('Signed contributions and total objective');

fprintf('All fixed-scenario objective component checks passed.\n');
