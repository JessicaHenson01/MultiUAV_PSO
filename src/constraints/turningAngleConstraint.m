function [TAC, numViolations, angles] = turningAngleConstraint(trajectory, env, params)
    segments = diff(trajectory,1,1);
    n = max(0,size(segments,1)-1);
    angles = nan(n,1);
    violations = false(n,1);
    for k = 1:n
        u = segments(k,:);
        v = segments(k+1,:);
        den = norm(u)*norm(v);
        if den == 0 || ~isfinite(den)
            violations(k) = true;
        else
            c = max(-1,min(1,dot(u,v)/den));
            angles(k) = acosd(c);
            violations(k) = angles(k) > params.maxTurnAngleDeg + 1e-10;
        end
    end
    numViolations = nnz(violations);
    TAC = params.penalty * numViolations;
end
