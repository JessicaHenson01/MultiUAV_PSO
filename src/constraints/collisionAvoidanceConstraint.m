function [CA, numViolations] = collisionAvoidanceConstraint(trajectory, otherTrajectories, params)
    numViolations = 0;
    for k = 1:numel(otherTrajectories)
        other = otherTrajectories{k};
        for i = 1:size(trajectory,1)
            delta = other - trajectory(i,:);
            distances = sqrt(sum(delta.^2,2));
            numViolations = numViolations + nnz(distances < params.minSafeDist);
        end
    end
    CA = params.penalty * numViolations;
end
