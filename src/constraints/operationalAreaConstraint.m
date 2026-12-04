function [OAC, numViolations] = operationalAreaConstraint(trajectory, env, params)

    x = trajectory(:, 1);
    y = trajectory(:, 2);
    z = trajectory(:, 3);
    invalidX = x < env.xLim(1) | x > env.xLim(2);
    invalidY = y < env.yLim(1) | y > env.yLim(2);
    invalidZ = z < env.zLim(1) | z > env.zLim(2);
    invalidValues = any(~isfinite(trajectory), 2);

    violations = invalidX | invalidY | invalidZ | invalidValues;
    numViolations = nnz(violations);
    OAC = params.penalty * numViolations;

end