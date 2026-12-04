function params = parameters()

    % Environment parameters

    params.gridSize = [20, 20];
    params.spaceSize = [20, 20, 1.5];
    params.cellSize = 50;

    % UAV parameters

    params.numUAVs = 4;
    params.numWaypoints = 8;
    params.unitPower = 20;
    params.uavSpeed = 10;

    % Paper specifies 0.2 m.
    params.minSafeDist = 0.2;

    % PSO parameters

    params.numParticles = 32;
    params.maxIterations = 100;

    % Conventional PSO
    params.standard.w = 0.7298;
    params.standard.c1 = 1.4960;
    params.standard.c2 = 1.4960;

    % Modified PSO
    params.modified.w = 0.8;
    params.modified.c1 = 2.0;
    params.modified.c2 = 2.0;

    params.particleSweep = [32, 64, 128, 150, 256, 512];

    % Experimental reproducibility

    params.seed = 0;
    params.experimentSeeds = 0:9;
    params.numTrials = length(params.experimentSeeds);
    params.benchmarkTarget = 8.0;

    % Terrain parameters
    % Implementation-specific assumptions

    params.numTerrainPeaks = 10;
    params.terrainResolution = 200;
    params.maxTerrainHeight = 1.2;

    params.terrainCenter = [
         5,  5;
         6,  8;
         9,  5;
         5, 12;
        11,  8;
        14, 13;
         9, 14;
         4,  9;
        13,  5;
        16,  8
    ];

    params.gamma = [
        0.15;
        0.30;
        0.20;
        0.40;
        0.25;
        0.50;
        0.35;
        0.20;
        0.45;
        0.30
    ];

    % Flight risk parameters

    params.riskRange = [1, 5];

    % Implementation-specific coefficients
    params.eta = 1;
    params.phiER = 1;
    params.phiHAR = 1;

    % Surveillance Area Importance (SAI)

    params.SAIRange = [4, 10];

    % Selected priority levels
    params.SAIHigh = 10;
    params.SAIMedium = 7;
    params.SAILow = 4;

    % Implementation-specific map geometry
    params.SAIEdgeWidth = 5;
    params.SAIMiddleWidth = 1;

    params.numCoverageCells = 4;

    % Objective function weights

    params.w1 = 1;
    params.w2 = 1;
    params.w3 = 1;

    params.SAIWeightSweep = 1:6;

    % Constraint parameters
    % Implementation-specific assumptions

    params.penalty = -10;
    params.maxTurnAngleDeg = 90;

end