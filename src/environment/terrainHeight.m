function height = terrainHeight(x, y, env)

    height = interp2(env.X, env.Y, env.Z, x, y, 'linear');
end