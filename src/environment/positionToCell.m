function [row, col] = positionToCell(x, y, env)

    numRows = env.gridSize(1);
    numCols = env.gridSize(2);

    dx = diff(env.xLim) / numCols;
    dy = diff(env.yLim) / numRows;
    col = floor((x - env.xLim(1)) / dx) + 1;
    row = floor((y - env.yLim(1)) / dy) + 1;
    col = max(1, min(numCols, col));
    row = max(1, min(numRows, row));
end