clear; clc; close all;
params = parameters();
env.coverageAreas = [0 2 0 2; 4 6 4 6; 8 10 8 10; 12 14 12 14];
cases = {[1 1 1; 5 5 1; 9 9 1; 13 13 1], ...
         [1 1 1; 3 3 1], [3 3 1; 7 7 1], ...
         [0 0 1; 14 14 1], [1 1 1]};
expected = [0;1;2;0;0];
V = zeros(numel(cases),1); CRC = V;
for k = 1:numel(cases)
    [CRC(k),V(k)] = coverageRangeConstraint(cases{k},env,params);
end
results = table((1:numel(cases))',V,CRC,'VariableNames',{'Test','Violations','CRC'});
disp(results);
assert(isequal(V,expected));
assert(isequal(CRC,params.penalty*expected));
env.coverageAreas = zeros(0,4);
[p,v] = coverageRangeConstraint([3 3 1],env,params);
assert(p == 0 && v == 0);
disp('All coverage range constraint validation tests passed.');
figure; bar(CRC); xlabel('Test case'); ylabel('CRC'); title('Coverage Range Constraint Validation'); grid on;
