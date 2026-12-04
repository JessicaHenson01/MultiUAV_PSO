% Offline integration test for fixed synthetic sample trajectories.
clear;
clc;
close all;

params = parameters();
rng(params.seed);
params.maxTurnAngleDeg = 90;  
assert(params.penalty == -10, 'This test expects a penalty of -10.');
assert(params.minSafeDist > 0, 'Minimum separation must be positive.');

% Controlled base environment
baseEnv = createEnviornment(params);
baseEnv.Z = zeros(size(baseEnv.Z));
baseEnv.riskMap = ones(params.gridSize);
baseEnv.SAIMap = 10 .* ones(params.gridSize);
baseEnv.restrictedAreas = zeros(0,4);
baseEnv.coverageAreas = [baseEnv.xLim(:)', baseEnv.yLim(:)'];

basePath = [0.5 0.5 0.5;
            5.5 0.5 0.5;
           10.5 0.5 0.5];

% Fixed synthetic test cases
paths = {basePath; basePath; basePath; ...
         [0.5 0.5 0.5; 5.5 0.5 0.5; 0.5 0.5 1.6]};
caseNames = {'Baseline'; 'High risk'; 'Multiple violations'; 'Turn and altitude'};
envs = repmat({baseEnv},4,1);
otherPaths = cell(4,1);
for k = 1:4
    otherPaths{k} = {};
end

% Case 2: Change risk only, leaving geometry unchanged.
envs{2}.riskMap = 5 .* ones(params.gridSize);

% Case 3: Introduce controlled violations on the fixed reference path.
envs{3}.Z = 0.75 .* ones(size(baseEnv.Z));
envs{3}.restrictedAreas = [5 6 0 1];
envs{3}.coverageAreas = [0 6 0 1];
otherPaths{3} = {[5.5 0.5 0.5]};

% Case 4 deliberately includes a turn over 90 degrees and an altitude
% outside the numerical domain; the horizontal samples remain in bounds.

% Independent expected constraint penalties
% Column order: AC, RAC, TAC, OAC, CRC, CA
expected = [  0   0   0   0   0   0;
              0   0   0   0   0   0;
            -30 -10   0   0 -10 -10;
              0   0 -10 -10   0   0];
expectedFconst = [0;0;-60;-20];

% Evaluate the existing functions on the same fixed input in each case
n = numel(paths);
penalties = zeros(n,6);
violations = zeros(n,6);
Fobj = zeros(n,1);
Fconst = zeros(n,1);
Fdyn = zeros(n,1);
components = zeros(n,3);

for k = 1:n
    trajectory = paths{k};
    env = envs{k};
    [penalties(k,1), violations(k,1)] = aerialConstraint(trajectory,env,params);
    [penalties(k,2), violations(k,2)] = restrictedAreaConstraint(trajectory,env,params);
    [penalties(k,3), violations(k,3)] = turningAngleConstraint(trajectory,env,params);
    [penalties(k,4), violations(k,4)] = operationalAreaConstraint(trajectory,env,params);
    [penalties(k,5), violations(k,5)] = coverageRangeConstraint(trajectory,env,params);
    [penalties(k,6), violations(k,6)] = collisionAvoidanceConstraint(trajectory,otherPaths{k},params);
    [Fobj(k),components(k,1),components(k,2),components(k,3)] = objectiveFunction(trajectory,env,params);
    p = penalties(k,:);
    Fconst(k) = constraintFunction(p(1),p(2),p(3),p(4),p(5),p(6));
    Fdyn(k) = dynamicFunction(trajectory,env,params,p(1),p(2),p(3),p(4),p(5),p(6));
end

% Results
results = table(caseNames,components(:,1),components(:,2),components(:,3), ...
    penalties(:,1),penalties(:,2),penalties(:,3),penalties(:,4),penalties(:,5),penalties(:,6), ...
    Fobj,Fconst,Fdyn,'VariableNames', ...
    {'Case','FEC','FFRE','FSAI','AC','RAC','TAC','OAC','CRC','CA','Fobj','Fconst','Fdyn'});
disp(results);

% Validation
assert(isequal(penalties,expected),'Individual constraint penalties differ from expected.');
assert(isequal(violations,expected ./ params.penalty),'Violation counts differ from expected.');
assert(isequal(Fconst,expectedFconst),'Combined penalty mismatch.');
assert(all(isfinite(Fobj)) && all(isfinite(Fdyn)),'Nonfinite fitness value.');
assert(abs(Fobj(1)-0.64955833) < 1e-5,'Baseline objective mismatch; check weights.');
assert(abs(Fobj(2)-(-0.046094)) < 1e-5,'High risk objective mismatch.');
assert(abs(Fobj(3)-Fobj(1)) < 1e-10,'Case 3 should preserve objective value.');
assert(all(abs(Fdyn-(Fobj+expectedFconst)) < 1e-10),'Dynamic fitness mismatch.');
disp('All fixed-scenario integration tests passed.');

% Plots
figure;
bar(penalties,'stacked');
xticklabels(caseNames);
xtickangle(15);
ylabel('Constraint penalty');
title('Fixed Scenario Constraint Evaluation');
legend('AC','RAC','TAC','OAC','CRC','CA','Location','best');
grid on;

figure;
bar([Fobj,Fdyn]);
xticklabels(caseNames);
xtickangle(15);
ylabel('Fitness');
title('Fixed Scenario Objective and Dynamic Fitness');
legend('Objective','Dynamic fitness','Location','best');
grid on;
