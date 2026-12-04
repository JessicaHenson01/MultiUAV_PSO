function [FSAI, totalSAI, waypointSAI] = areaImportance(trajectory, env, params)
    Nw = size(trajectory,1);
    Ni = params.numCoverageCells;
    vmax = params.SAIHigh;
    waypointSAI = zeros(Nw  , 1);

    for i = 1:Nw
        x = trajectory(i,1);
        y = trajectory(i,2);

        idx = getCoverageCells(x,y,env);
        waypointSAI(i) = sum(env.SAIMap(idx));
    end

    totalSAI = sum(waypointSAI);
    FSAI = totalSAI / (Nw * Ni * vmax);
end