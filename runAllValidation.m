function runAllValidation()

    rootDir = fileparts(mfilename('fullpath'));

    setup();

    outputDir = fullfile(rootDir, ...
        'results', 'final', 'validation');

    testNames = {
        'demoEnvironment'
        'testPSO'
        'testPSOHistory'
        'testTerrainHeight'
        'testEnergyConsumption'
        'testFlightRisk'
        'testAreaImportance'
        'testObjFunction'
        'testAerialConstraint'
        'testRestrictedAreaConstraint'
        'testTurningAngleConstraint'
        'testOperationalAreaconstraint'
        'testCoverageRangeConstraint'
        'testCollisionAvoidanceConstraint'
        'testConstraintFunction'
        'testDynamicFunction'
        'testBresenhamLine'
        'testIntegratedEvaluation'
    };

    numTests = length(testNames);
    passed = false(numTests, 1);
    messages = strings(numTests, 1);

    for i = 1:numTests

        close all;

        testName = testNames{i};

        testOutputDir = fullfile(outputDir, testName);

        if ~exist(testOutputDir, 'dir')
            mkdir(testOutputDir);
        end

        fprintf('\nRunning %s...\n', testName);

        diary(fullfile(testOutputDir, 'console.txt'));

        try

            % Run scripts in the base workspace so that
            % their clear commands do not clear this function
            evalin('base', testName);

            saveExperimentFigures(testOutputDir);

            passed(i) = true;
            messages(i) = "Passed";

        catch ME

            messages(i) = string(ME.message);
            fprintf('FAILED: %s\n', ME.message);

        end

        diary off;

    end

    % Save validation summary

    results = table(string(testNames), passed, messages, 'VariableNames', {'Test', 'Passed', 'Message'});

    disp(results);

    writetable(results, fullfile(outputDir, 'validationSummary.csv'));

    fprintf('\nPassed %d of %d validation scripts.\n', nnz(passed), numTests);

end