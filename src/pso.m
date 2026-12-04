function [gbest, gbestFitness, history] = pso(fitnessFcn, lowerBound, upperBound, params, config)

    pnum = params.numParticles;
    maxiter = params.maxIterations;

    w = config.w;
    c1 = config.c1;
    c2 = config.c2;

    nDim = length(lowerBound);
    searchRange = upperBound - lowerBound;

    X = lowerBound + rand(pnum,nDim) .* searchRange;

    V = (2 * rand(pnum,nDim) - 1) .* (0.1 .* searchRange);

    personalBestPositions = X;
    personalBestFitness = zeros(pnum, 1);
   
    for i = 1:pnum
        personalBestFitness(i) = fitnessFcn(X(i, :));
    end

    [gbestFitness, bestIndex] = max(personalBestFitness);
    gbest = personalBestPositions(bestIndex, :);
    history.bestFitness = zeros(maxiter, 1);
    history.avgFitness = zeros(maxiter, 1);
    history.minFitness = zeros(maxiter, 1);
    history.iterationBestFitness = zeros(maxiter, 1);

    for k = 1:maxiter
        r1 = rand(pnum, nDim);
        r2 = rand(pnum,nDim);

        V = w * V + c1 * r1 .* (personalBestPositions - X) + ...
            c2 * r2 .* (gbest - X);
        X = min(max(X + V, lowerBound), upperBound);

        fitnessValues = zeros(pnum,1);
        for i = 1:pnum
            fitnessValues(i) = fitnessFcn(X(i, :));

            if fitnessValues(i) > personalBestFitness(i)
                personalBestPositions(i, :) = X(i, :);
                personalBestFitness(i) = fitnessValues(i);
            end
        end

        [iterationBest, bestIndex] = max(personalBestFitness);
        if iterationBest > gbestFitness
            gbestFitness = iterationBest;
            gbest = personalBestPositions(bestIndex, :);
        end

        history.bestFitness(k) = gbestFitness;
        history.avgFitness(k) = mean(fitnessValues);
        history.minFitness(k) = min(fitnessValues);
        history.iterationBestFitness(k) = max(fitnessValues);
    end

end