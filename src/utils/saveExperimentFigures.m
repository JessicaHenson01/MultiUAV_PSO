function saveExperimentFigures(outputDir)

    if ~exist(outputDir, 'dir')
        mkdir(outputDir);
    end

    figs = findall(groot, 'Type', 'figure');

    % Handle scripts that do not generate figures
    if isempty(figs)
        fprintf('No figures to save.\n');
        return;
    end

    [~, order] = sort([figs.Number]);
    figs = figs(order);

    for i = 1:length(figs)

        filename = sprintf('Figure_%02d', i);

        savefig(figs(i), ...
            fullfile(outputDir, [filename '.fig']));

        exportgraphics(figs(i), ...
            fullfile(outputDir, [filename '.png']), ...
            'Resolution', 300);

    end

    fprintf('Saved %d figures to:\n%s\n', ...
        length(figs), outputDir);

end
