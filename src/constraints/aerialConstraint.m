function [AC, numViolations] = ...
    aerialConstraint(trajectory, env, params)

    x = trajectory(:,1);
    y = trajectory(:,2);
    z = trajectory(:,3);

    heights = terrainHeight(x, y, env);
    violations = z < heights;
    numViolations = nnz(violations);
    AC = params.penalty * numViolations;

end