function [FEC, totalEnergy, totalDist, totalTime] = energyConsumption(trajectory, params)

    Nw = size(trajectory, 1);
    Pw = params.unitPower;
    v = params.uavSpeed;

    delta = diff(trajectory, 1, 1);

    dists = sqrt(sum(delta.^2, 2));

    totalDist = sum(dists);

    flightTimes =dists ./ v;
    totalTime = sum(flightTimes);

    EC = Pw .* flightTimes;

    totalEnergy = sum(EC);

    dmax = sqrt(sum(params.spaceSize.^2));
    maxEC = (Nw - 1) * Pw * dmax / v;

    FEC = totalEnergy / maxEC;

end