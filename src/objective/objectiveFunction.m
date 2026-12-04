function [Fobj, FEC, FFRE, FSAI] = objectiveFunction(trajectory, env, params)

    FEC = energyConsumption(trajectory, params);
    FFRE = flightRisk(trajectory, env, params);
    FSAI = areaImportance(trajectory, env, params);

    w1 = params.w1;
    w2 = params.w2;
    w3 = params.w3;
    Fobj = -w1 * FEC - w2 * FFRE + w3 * FSAI;

end
