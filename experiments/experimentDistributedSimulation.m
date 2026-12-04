function experimentDistributedSimulation(numParticles, maxRounds)
    % E05: Synthetic coverage simulation, not a flight controller.
    if nargin < 1
        numParticles = 150;
    end
    if nargin < 2
        maxRounds = 20;
    end

    validateattributes(numParticles, {'numeric'}, {'scalar','integer','positive'});
    validateattributes(maxRounds, {'numeric'}, {'scalar','integer','positive'});
    close all;

    rootDir = fileparts(fileparts(mfilename('fullpath')));
    addpath(genpath(fullfile(rootDir,'src')));

    params = parameters();
    params.numUAVs = 4;
    params.numWaypoints = 8;
    params.numParticles = numParticles;
    params.maxIterations = 100;
    params.maxTurnAngleDeg = 90; % assumption
    params.minSafeDist = 0.2;
    params.w1 = 1;
    params.w2 = 1;
    params.w3 = 1;

    rng(params.seed,'twister');
    env = createEnviornment(params);
    assert(isequal(size(env.SAIMap), [20 20]),'Expected a 20-by-20 grid.');
    assert(all(abs([diff(env.xLim), diff(env.yLim)]-[20 20]) < 1e-9), 'This coverage example assumes one grid unit per cell.');

    env.restrictedAreas = [9 11 9 11] + [env.xLim(1) env.xLim(1) env.yLim(1) env.yLim(1)];
    env.coverageAreas = [env.xLim(:)' env.yLim(:)'];
    [CX, CY] = meshgrid(env.xLim(1)+(0.5:19.5), env.yLim(1)+(0.5:19.5));
    for k = 1:size(env.restrictedAreas, 1)
        a = env.restrictedAreas(k, :);
        inside = CX >= a(1) & CX <= a(2) & CY >= a(3) & CY <= a(4);
        env.SAIMap(inside) = 0;
    end
    initialEnv = env;
    target = env.SAIMap > 0;
    assert(nnz(target) > 0,'No eligible cells.');

    % Starting positions
    x = env.xLim;
    y = env.yLim;
    z = env.zLim;
    alt = z(2)-0.05*diff(z);
    homes = [x(1)+.5 y(1)+.5 alt; x(2)-.5 y(1)+.5 alt; x(1)+.5 y(2)-.5 alt; x(2)-.5 y(2)-.5 alt];

    positions = homes;
    paths = num2cell(homes, 2);
    coverageHistory = 0;
    logRows = zeros(0, 14);
    phase = strings(0, 1);
    noProgress = 0;
    stopReason = "Round limit";

    if numParticles == 150 && maxRounds == 20
        out = fullfile(rootDir,'results','final','E05_DistributedSimulation');
    else
        out = fullfile(rootDir,'results','smoke', sprintf('E05_%dparticles_%drounds', numParticles, maxRounds));
    end
    if ~exist(out,'dir')
        mkdir(out);
    end

    % Sequential shared-state simulation
    for roundNumber = 1:maxRounds
        previousRemaining = nnz(env.SAIMap > 0);
        roundPaths = num2cell(positions, 2);
        for u = 1:params.numUAVs
            if ~any(env.SAIMap(:) > 0)
                break;
            end
            others = roundPaths;
            others(u) = [];
            [candidate, best, elapsed] = planBatch(positions(u, :), [], others, env, params);
            [fobj, fec, ffre, fsai] = objectiveFunction(candidate, env, params);
            p = pathPenalties(candidate, others, env, params);
            hit = rasterCoverage(candidate, env) & target & env.SAIMap > 0;
            newCells = nnz(hit);
            sampledOK = sampleCheck(candidate, env, params);
            accepted = all(p == 0) && sampledOK && newCells > 0;
            if accepted
                env.SAIMap(hit) = 0;
                positions(u, :) = candidate(end, :);
                paths{u} = [paths{u}; candidate(2:end, :)];
                roundPaths{u} = candidate;
            else
                newCells = 0;
            end
            logRows(end+1, :) = [roundNumber u accepted newCells nnz(env.SAIMap > 0) fobj fec ffre fsai sum(p) best sampledOK elapsed size(candidate, 1)];
            phase(end+1, 1) = "Coverage";
        end
        remaining = nnz(env.SAIMap > 0);
        coverageHistory(end+1, 1) = 100*(1-remaining/nnz(target));
        fprintf('Round %d: %d/%d cells covered (%.2f%%)\n', roundNumber, nnz(target)-remaining, nnz(target), coverageHistory(end));
        if remaining == 0
            stopReason = "All eligible cells covered";
            break;
        end
        if remaining == previousRemaining
            noProgress = noProgress+1;
        else
            noProgress = 0;
        end
        if noProgress >= 3
            stopReason = "No progress for three rounds";
            break;
        end
    end

    % Return to starting positions without updating coverage.
    returned = false(params.numUAVs, 1);
    roundPaths = num2cell(positions, 2);
    for u = 1:params.numUAVs
        if norm(positions(u, :)-homes(u, :)) < 1e-9
            returned(u) = true;
            continue;
        end
        others = roundPaths;
        others(u) = [];
        [candidate, best, elapsed] = planBatch(positions(u, :), homes(u, :), others, env, params);
        [fobj, fec, ffre, fsai] = objectiveFunction(candidate, env, params);
        p = pathPenalties(candidate, others, env, params);
        sampledOK = sampleCheck(candidate, env, params);
        returned(u) = all(p == 0) && sampledOK;
        if returned(u)
            positions(u, :) = candidate(end, :);
            paths{u} = [paths{u};candidate(2:end, :)];
            roundPaths{u} = candidate;
        end
        logRows(end+1, :) = [roundNumber+1 u returned(u) 0 nnz(env.SAIMap > 0) fobj fec ffre fsai sum(p) best sampledOK elapsed size(candidate, 1)];
        phase(end+1, 1) = "Return";
    end

    results = array2table(logRows,'VariableNames', {'Round','UAV','Accepted','NewCells', 'RemainingCells','Fobj','FEC','FFRE','FSAI','Fconst','BestFitness', 'SampleCheckPassed','RuntimeSeconds','Waypoints'});
    results.Phase = phase;
    lengthUnits = cellfun(@(p)sum(vecnorm(diff(p, 1, 1), 2, 2)), paths);
    departed = cellfun(@(p)size(p, 1) > 1, paths);
    summary = table((1:params.numUAVs)', lengthUnits(:), departed(:), returned, 'VariableNames', {'UAV','PathLengthSimulationUnits','Departed','AtInitialLocation'});
    coveragePct = coverageHistory(end);
    coveredMask = target & env.SAIMap == 0;
    assert(nnz(coveredMask)+nnz(env.SAIMap > 0) == nnz(target));
    assert(all(diff(coverageHistory) >= -1e-9));
    assert(all(results.Fconst(results.Accepted == 1) == 0));
    fprintf('\nFinal coverage: %.2f%%\nStop reason: %s\nAt initial location: %d/%d\n', coveragePct, char(stopReason), nnz(returned), params.numUAVs);
    disp(summary);

    writetable(results, fullfile(out,'simulationBatches.csv'));
    writetable(summary, fullfile(out,'simulationSummary.csv'));

    runSummary = table(coveragePct, nnz(coveredMask), nnz(target), stopReason, numParticles, maxRounds, roundNumber, params.seed, nnz(departed), nnz(returned), 'VariableNames', {'CoveragePercent','CoveredCells','EligibleCells','StopReason', 'Particles','MaxRounds','RoundsExecuted','Seed','Departed','AtInitialLocation'});
    writetable(runSummary, fullfile(out,'simulationRunSummary.csv'));
    writetable(table((0:numel(coverageHistory)-1)', coverageHistory(:), 'VariableNames', {'Round','CoveragePercent'}), fullfile(out,'coverageHistory.csv'));

    save(fullfile(out,'simulationResults.mat'),'params','initialEnv','env','paths', 'homes','target','coveredMask','coverageHistory','coveragePct','stopReason', 'returned','results','summary','maxRounds');

    figure('Name','Synthetic paths');
    imagesc(x(1)+[.5 19.5], y(1)+[.5 19.5], initialEnv.SAIMap);
    axis xy equal tight;
    hold on;
    colorbar;
    colors = lines(params.numUAVs);
    for u = 1:params.numUAVs
        plot(paths{u}(:, 1), paths{u}(:, 2),'-o','Color', colors(u, :), ...
            'LineWidth', 1.4,'MarkerSize', 3,'DisplayName', sprintf('UAV %d', u));
    end
    xlabel('X (simulation units)');
    ylabel('Y (simulation units)');
    title('E05: Synthetic 2-D path projections');
    legend('Location','best');

    figure('Name','Synthetic 3-D paths');
    [X, Y] = meshgrid(linspace(x(1), x(2), size(env.Z, 2)), linspace(y(1), y(2), size(env.Z, 1)));
    surf(X, Y, env.Z,'EdgeColor','none','FaceAlpha', 0.65,'HandleVisibility','off');
    hold on;
    for u = 1:params.numUAVs
        p = paths{u};
        plot3(p(:, 1), p(:, 2), p(:, 3),'-o','Color', colors(u, :), 'LineWidth', 1.5,'MarkerSize', 3,'DisplayName', sprintf('UAV %d', u));
    end
    xlabel('X');
    ylabel('Y');
    zlabel('Z (abstract units)');
    grid on;
    view(3);
    title('E05: Synthetic 3-D paths');
    legend('Location','best');

    figure('Name','Coverage history');
    plot(0:numel(coverageHistory)-1, coverageHistory,'-o');
    ylim([0 100]);
    xlabel('Coverage round');
    ylabel('Eligible cells covered (%)');
    grid on;
    title(sprintf('Coverage progress: %.2f%%', coveragePct));

    figure('Name','Final coverage mask');
    status = double(target)+double(coveredMask);
    imagesc(x(1)+[.5 19.5], y(1)+[.5 19.5], status);
    axis xy equal tight;
    clim([0 2]);
    cb = colorbar;
    cb.Ticks = [0 1 2];
    cb.TickLabels = {'Excluded','Remaining','Covered'};
    xlabel('X (simulation units)');
    ylabel('Y (simulation units)'); title('Coverage-phase final cell status');

    if exist('saveExperimentFigures','file') == 2
        saveExperimentFigures(out);
    end
end

function [path, best, elapsed] = planBatch(start, finish, others, env, params)
    nFree = params.numWaypoints-1-~isempty(finish);
    lb = repmat([env.xLim(1), env.yLim(1), env.zLim(1)], 1, nFree);
    ub = repmat([env.xLim(2), env.yLim(2), env.zLim(2)], 1, nFree);
    t = tic;
    [x, best] = pso(@(v)fitness(v, start, finish, others, env, params), lb, ub, params, params.modified);
    elapsed = toc(t);
    path = decodeBatch(x, start, finish);
end

function path = decodeBatch(v, start, finish)
    path = [start;decodeTrajectory(v(:).');finish];
end

function value = fitness(v, start, finish, others, env, params)
    path = decodeBatch(v, start, finish);
    p = pathPenalties(path, others, env, params);
    value = dynamicFunction(path, env, params, p(1), p(2), p(3), p(4), p(5), p(6));
    if ~isfinite(value)
        value = -1e9;
    end
end

function p = pathPenalties(path, others, env, params)
    p = [aerialConstraint(path, env, params), restrictedAreaConstraint(path, env, params), turningAngleConstraint(path, env, params), operationalAreaConstraint(path, env, params),coverageRangeConstraint(path, env, params), collisionAvoidanceConstraint(path, others, params)];
end

function ok = sampleCheck(path, env, params)
    % Discrete checks only, not a continuous safety guarantee.
    samples = path(1, :);
    for j = 1:size(path, 1)-1
        d = path(j+1, :)-path(j, :);
        n = max(1, ceil(norm(d)/0.25));
        samples = [samples;path(j, :)+(1:n)'/n.*d];
    end
    ok = aerialConstraint(samples, env, params) == 0 && restrictedAreaConstraint(samples, env, params) == 0 && operationalAreaConstraint(samples, env, params) == 0;
end

function mask = rasterCoverage(path, env)
    % Assumed 2-by-2 cell footprint.
    [nr, nc] = size(env.SAIMap);
    mask = false(nr, nc);
    col = min(nc, max(1, floor(path(:, 1)-env.xLim(1))+1));
    row = min(nr, max(1, floor(path(:, 2)-env.yLim(1))+1));
    for j = 1:size(path, 1)-1
        cells = bresenhamLine(col(j), row(j), col(j+1), row(j+1));
        for k = 1:size(cells, 1)
            c = cells(k, 1);
            r = cells(k, 2);
            mask(r:min(r+1, nr), c:min(c+1, nc)) = true;
        end
    end
end
