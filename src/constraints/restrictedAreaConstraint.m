function [RAC, numViolations] = restrictedAreaConstraint(trajectory, env, params)
    areas = env.restrictedAreas;
    x = trajectory(:,1);
    y = trajectory(:,2);
    violations = false(size(x));
    for k = 1:size(areas,1)
        r = areas(k,:);
        violations = violations | (x >= r(1) & x <= r(2) & ...
                                    y >= r(3) & y <= r(4));
    end
    numViolations = nnz(violations);
    RAC = params.penalty * numViolations;
end
