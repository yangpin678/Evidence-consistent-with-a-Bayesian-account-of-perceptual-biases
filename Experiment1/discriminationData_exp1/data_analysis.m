%% Effect of viewing distance on discrimination thresholds
% Paired-samples t-tests with Holm correction
% Requires Statistics and Machine Learning Toolbox.

clear;
clc;

%% Load data

T = readtable('discrimination_thresholds.csv');

cue_conditions = {'texture', 'stereo', 'combined'};
slants = [30, 60];

alpha = 0.05;
results = table();

%% Paired-samples t-tests

for c = 1:length(cue_conditions)

    for s = 1:length(slants)

        % Identify corresponding columns
        col90 = sprintf('threshold_%s_90cm_%ddeg', ...
            cue_conditions{c}, slants(s));

        col180 = sprintf('threshold_%s_180cm_%ddeg', ...
            cue_conditions{c}, slants(s));

        % Extract discrimination thresholds
        data90 = T.(col90);
        data180 = T.(col180);

        % Remove incomplete pairs
        valid = isfinite(data90) & isfinite(data180);

        data90 = data90(valid);
        data180 = data180(valid);

        n = length(data90);

        %% Descriptive statistics

        mean90 = mean(data90);
        mean180 = mean(data180);

        sem90 = std(data90) / sqrt(n);
        sem180 = std(data180) / sqrt(n);

        mean_diff = mean(data180 - data90);

        %% Two-tailed paired-samples t-test

        [~, p, CI, stats] = ttest(data180, data90);

        %% Effect sizes

        % Cohen's dz
        cohens_dz = stats.tstat / sqrt(n);

        % Partial eta squared
        eta_p2 = stats.tstat^2 / ...
            (stats.tstat^2 + stats.df);

        %% Store results

        new_row = table( ...
            string(cue_conditions{c}), ...
            slants(s), ...
            n, ...
            mean90, sem90, ...
            mean180, sem180, ...
            mean_diff, ...
            stats.tstat, ...
            stats.df, ...
            p, ...
            cohens_dz, ...
            eta_p2, ...
            CI(1), CI(2), ...
            'VariableNames', { ...
            'Cue', ...
            'Slant_deg', ...
            'N', ...
            'Mean_90cm', ...
            'SEM_90cm', ...
            'Mean_180cm', ...
            'SEM_180cm', ...
            'Mean_Difference', ...
            't', ...
            'df', ...
            'p_uncorrected', ...
            'Cohens_dz', ...
            'PartialEtaSquared', ...
            'CI95_Lower', ...
            'CI95_Upper'});

        results = [results; new_row];

    end
end

%% Holm-Bonferroni correction

%% Holm correction separately for each simulated slant

results.p_Holm = nan(height(results), 1);

for s = 1:length(slants)

    idx = find(results.Slant_deg == slants(s));

    p_values = results.p_uncorrected(idx);
    m = length(p_values);

    [p_sorted, order] = sort(p_values);

    p_adjusted = p_sorted .* (m:-1:1)';
    p_adjusted = min(cummax(p_adjusted), 1);

    results.p_Holm(idx(order)) = p_adjusted;

end

results.Significant = results.p_Holm <= 0.05;

%% Display statistical results

fprintf('\nHolm-adjusted paired-samples t-tests\n');
fprintf('====================================\n');

for i = 1:height(results)

    fprintf(['%s, %d deg: t(%d) = %.3f, ', ...
        'p = %.6f, Holm-adjusted p = %.6f, ', ...
        'dz = %.3f\n'], ...
        char(results.Cue(i)), ...
        results.Slant_deg(i), ...
        results.df(i), ...
        results.t(i), ...
        results.p_uncorrected(i), ...
        results.p_Holm(i), ...
        results.Cohens_dz(i));

end

disp(results);

%% Export results

writetable(results, ...
    'discrimination_distance_Holm_ttest_results.csv');