function [CRC, numViolations] = coverageRangeConstraint(trajectory, env, params)
    areas = env.coverageAreas;
    x = trajectory(:,1);
    y = trajectory(:,2);
    if isempty(areas)
        CRC = 0;
        numViolations = 0;
        return;
    end
    inside = false(size(x));
    for k = 1:size(areas,1)
        r = areas(k,:);
        inside = inside | (x >= r(1) & x <= r(2) & ...
                           y >= r(3) & y <= r(4));
    end
    numViolations = nnz(~inside);
    CRC = params.penalty * numViolations;
end
