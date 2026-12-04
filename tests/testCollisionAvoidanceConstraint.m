clear; clc; close all;
params = parameters();
d = params.minSafeDist;
assert(d > 0);
trajectory = [0 0 0; 10*d 0 0];
cases = {{[0 2*d 0;10*d 2*d 0]}, ...
         {[0 d/2 0]}, {[0 0 0;10*d 0 0]}, ...
         {[0 d 0]}, {[0 0 d/2]}, ...
         {[0 0 0],[10*d 0 0]}, {}};
expected = [0;1;2;0;1;2;0];
V = zeros(numel(cases),1); CA = V;
for k = 1:numel(cases)
    [CA(k),V(k)] = collisionAvoidanceConstraint(trajectory,cases{k},params);
end
results = table((1:numel(cases))',V,CA,'VariableNames',{'Test','Violations','CA'});
disp(results);
assert(isequal(V,expected));
assert(isequal(CA,params.penalty*expected));
disp('All collision avoidance constraint validation tests passed.');
figure; bar(CA); xlabel('Test case'); ylabel('CA'); title('Collision Avoidance Constraint Validation'); grid on;
