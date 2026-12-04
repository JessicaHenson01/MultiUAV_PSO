function idx = getCoverageCells(x, y, env)

    [row, col] = positionToCell(x, y, env);

    rows = [row, row, row+1, row+1];
    cols = [col, col+1, col, col+1];

    validMask = rows >= 1 & rows <= env.gridSize(1) & cols >= 1 & cols <= env.gridSize(2);

    idx = sub2ind(env.gridSize, rows(validMask), cols(validMask));
    idx = unique(idx);

end