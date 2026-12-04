function trajectory = decodeTrajectory(particle)
    numWaypoints = length(particle) / 3;

    trajectory = reshape(particle, 3, numWaypoints)';
end