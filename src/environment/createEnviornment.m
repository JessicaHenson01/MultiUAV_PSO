function env = createEnviornment(params)

    env.xLim = [0, params.spaceSize(1)];
    env.yLim = [0, params.spaceSize(2)];
    env.zLim = [0, params.spaceSize(3)];

    x = linspace(env.xLim(1), env.xLim(2), params.terrainResolution);
    y = linspace(env.yLim(1), env.yLim(2), params.terrainResolution);
    [X, Y] = meshgrid(x, y);
    Z = zeros(size(X));

    % Shekel Foxhole function
    for a = 1:params.numTerrainPeaks
        etaX = params.terrainCenter(a, 1);
        etaY = params.terrainCenter(a, 2);

        gamma = params.gamma(a);

        denominator = (X - etaX).^2 + (Y - etaY).^2 + gamma;

        Z = Z + 0.1 ./ denominator;
    end 

    % Normlaize terrian
    Z = Z ./ max(Z(:));
    Z = Z .* params.maxTerrainHeight;

    env.X = X;
    env.Y = Y;
    env.Z = Z;

    env.gridSize = params.gridSize;
    env.cellSize = params.cellSize;

    % Env Risk Map
    env.riskMap = randi(params.riskRange, params.gridSize(1), params.gridSize(2));

    % Surveillance Area
    numRows = params.gridSize(1);
    numCols = params.gridSize(2);
    [rows, cols] = ndgrid(1:numRows, 1:numCols);
    
    edgeDist = min(min(rows - 1, numRows - rows), min(cols - 1, numCols - cols));
    
    env.SAIMap = params.SAILow .* ones(numRows, numCols);
    env.SAIMap(edgeDist < (params.SAIEdgeWidth + params.SAIMiddleWidth)) = params.SAIMedium;
    env.SAIMap(edgeDist < params.SAIEdgeWidth) = params.SAIHigh;
    env.initialSAIMap = env.SAIMap;
    env.coveredMap = false(numRows, numCols);

    % Restricted Area
    env.restrictedMap = false(params.gridSize);

end