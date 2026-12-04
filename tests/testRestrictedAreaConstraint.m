clear; clc; close all;
params = parameters();
env.restrictedAreas = [4 6 4 6; 5 7 5 7];
cases = {[1 1 1; 8 8 1], [4 4 1; 8 8 1], ...
         [5 5 1; 6 6 1], [7 7 1], [3 5 1]};
expected = [0; 1; 2; 1; 0];
V = zeros(numel(cases),1); RAC = V;
for k = 1:numel(cases)
    [RAC(k),V(k)] = restrictedAreaConstraint(cases{k},env,params);
end
results = table((1:numel(cases))',V,RAC,'VariableNames',{'Test','Violations','RAC'});
disp(results);
assert(isequal(V,expected));
assert(isequal(RAC,params.penalty*expected));
env.restrictedAreas = zeros(0,4);
[p,v] = restrictedAreaConstraint([5 5 1],env,params);
assert(p == 0 && v == 0);
disp('All restricted area constraint validation tests passed.');
figure; bar(RAC); xlabel('Test case'); ylabel('RAC'); title('Restricted Area Constraint Validation'); grid on;
