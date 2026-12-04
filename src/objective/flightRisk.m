function [FFRE, totalRisk, totalER, totalHAR] = flightRisk(trajectory, env, params)

    Nw = size(trajectory,1);

    eta = params.eta;
    phiER = params.phiER;
    phiHAR = params.phiHAR;

    [row, colormap] = positionToCell(trajectory(:,1), trajectory(:,2), env);

    idx = sub2ind(size(env.riskMap), row, colormap);

    waypointRisk = env.riskMap(idx);
    ER = waypointRisk(1:end-1) + waypointRisk(2:end);
    HAR = eta .* abs(diff(trajectory(:,3)));

    totalER = phiER .* sum(ER);
    totalHAR = phiHAR .* sum(HAR);

    FRE = phiER .* ER + phiHAR .* HAR;

    totalRisk = sum(FRE);

    maxER = params.riskRange(2);
    Z = diff(env.zLim);

    maxFRE = (Nw - 1) * (phiHAR * eta * Z + phiER * 2 * maxER);

    FFRE = totalRisk /maxFRE;
end