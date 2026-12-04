clear; clc; close all;
params = parameters();
params.maxTurnAngleDeg = 90;
env = struct();
cases = {[0 0 0;1 0 0;2 0 0], ...
         [0 0 0;1 0 0;2 1 0], ...
         [0 0 0;1 0 0;1 1 0], ...
         [0 0 0;1 0 0;0 0 0], ...
         [0 0 0;1 0 0;0 0 0;1 0 0], ...
         [0 0 0;0 0 0;1 0 0], ...
         [0 0 0;1 0 0], ...
         [0 0 0;1 0 0;1 0 1]};
expected = [0;0;0;1;2;1;0;0];
V = zeros(numel(cases),1); TAC = V;
for k = 1:numel(cases)
    [TAC(k),V(k),angles] = turningAngleConstraint(cases{k},env,params);
    if k == 2, assert(abs(angles-45) < 1e-9); end
    if k == 3 || k == 8, assert(abs(angles-90) < 1e-9); end
    if k == 4, assert(abs(angles-180) < 1e-9); end
end
results = table((1:numel(cases))',V,TAC,'VariableNames',{'Test','Violations','TAC'});
disp(results);
assert(isequal(V,expected));
assert(isequal(TAC,params.penalty*expected));
disp('All turning angle constraint validation tests passed.');
figure; bar(TAC); xlabel('Test case'); ylabel('TAC'); title('Turning Angle Constraint Validation'); grid on;
