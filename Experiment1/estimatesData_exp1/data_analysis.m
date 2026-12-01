%% Repeated-measures ANOVA for estimated slant and perceptual gain
% Requires Statistics and Machine Learning Toolbox.
% All three experimental factors are within-subject factors.

clear;
clc;

cue_conditions = {'texture', 'stereo', 'combined'};
distances = [90, 180];

dependent_variables = {'estimated_slant', 'perceptual_gain'};

for dv = 1:length(dependent_variables)

    variable = dependent_variables{dv};

    if dv == 1
        slants = 0:10:70;
    else
        slants = 10:10:70;
    end

    data = [];
    variable_names = {};

    Cue = {};
    Distance = [];
    Slant = [];

    %% Load data from CSV files

    for c = 1:length(cue_conditions)

        for d = 1:length(distances)

            filename = sprintf('%s_%s_%d.csv', ...
                variable, cue_conditions{c}, distances(d));

            T = readtable(filename);

            % Match participant IDs across conditions
            if isempty(data)
                subjects = T.participant_id;
            else
                [found, loc] = ismember(subjects, T.participant_id);

                assert(all(found) && ...
                    height(T) == numel(subjects), ...
                    'Participant IDs do not match.');

                T = T(loc,:);
            end

            for s = 1:length(slants)

                column_name = sprintf('%s_%d_deg', ...
                    variable, slants(s));

                data(:,end+1) = T.(column_name);

                variable_names{end+1} = sprintf( ...
                    '%s_%d_%d', cue_conditions{c}, ...
                    distances(d), slants(s));

                Cue{end+1,1} = cue_conditions{c};
                Distance(end+1,1) = distances(d);
                Slant(end+1,1) = slants(s);

            end
        end
    end

    %% Construct repeated-measures design

    data_table = array2table(data, ...
        'VariableNames', variable_names);

    within_design = table( ...
        categorical(Cue), ...
        categorical(Distance), ...
        categorical(Slant), ...
        'VariableNames', {'Cue', 'Distance', 'Slant'});

    %% Fit repeated-measures model

    formula = sprintf('%s-%s ~ 1', ...
        variable_names{1}, variable_names{end});

    rm = fitrm(data_table, formula, ...
        'WithinDesign', within_design);

    %% Three-way repeated-measures ANOVA

    anova_results = ranova(rm, ...
        'WithinModel', 'Cue*Distance*Slant');

    fprintf('\n====================================\n');
    fprintf('Repeated-measures ANOVA: %s\n', variable);
    fprintf('====================================\n');

    disp(anova_results);

    %% Mauchly's test of sphericity

    sphericity_results = mauchly(rm);

    disp('Mauchly''s test of sphericity:');
    disp(sphericity_results);

    %% Greenhouse-Geisser and Huynh-Feldt epsilon

    epsilon_results = epsilon(rm);

    disp('Sphericity corrections:');
    disp(epsilon_results);

end

%%
%% Orthogonal polynomial contrast analysis
% Test linear and nonlinear trends in estimated slant
% separately for each cue condition and viewing distance.

cue_conditions = {'texture', 'stereo', 'combined'};
distances = [90, 180];
slants = 0:10:70;

nLevels = length(slants);

%% Generate orthogonal polynomial contrast coefficients

% Standardize slant levels for numerical stability
x = (slants(:) - mean(slants)) / std(slants);

% Construct polynomial basis
X = zeros(nLevels, nLevels);

for p = 0:nLevels-1
    X(:,p+1) = x.^p;
end

% Orthogonalize polynomial basis
[Q,R] = qr(X,0);

% Standardize coefficient signs
Q = Q * diag(sign(diag(R)));

% Remove the intercept (constant component)
contrast_weights = Q(:,2:end);

contrast_names = { ...
    'Linear', ...
    'Quadratic', ...
    'Cubic', ...
    'Fourth-order', ...
    'Fifth-order', ...
    'Sixth-order', ...
    'Seventh-order'};

%% Display contrast coefficients

disp('Orthogonal polynomial contrast coefficients:');

disp(array2table(contrast_weights, ...
    'VariableNames', { ...
    'Linear', 'Quadratic', 'Cubic', ...
    'Fourth', 'Fifth', 'Sixth', 'Seventh'}));

%% Initialize results table

results = table();

%% Perform polynomial contrast tests

for c = 1:length(cue_conditions)

    for d = 1:length(distances)

        filename = sprintf('estimated_slant_%s_%d.csv', ...
            cue_conditions{c}, distances(d));

        T = readtable(filename);

        % Select estimated slant columns explicitly
        column_names = arrayfun( ...
            @(s) sprintf('estimated_slant_%d_deg', s), ...
            slants, 'UniformOutput', false);

        Y = T{:,column_names};

        % Retain participants with complete observations
        Y = Y(all(isfinite(Y),2),:);

        n = size(Y,1);

        fprintf('\n====================================\n');
        fprintf('%s, %d cm\n', ...
            cue_conditions{c}, distances(d));
        fprintf('====================================\n');

        for p = 1:nLevels-1

            % Compute participant-level contrast scores
            contrast_scores = Y * contrast_weights(:,p);

            % Test whether the contrast differs from zero
            [~, p_value, CI, stats] = ...
                ttest(contrast_scores, 0);

            % Convert t statistic to equivalent F statistic
            F = stats.tstat^2;

            df1 = 1;
            df2 = stats.df;

            % Partial eta squared
            eta_p2 = F / (F + df2);

            % Cohen's dz
            cohens_dz = stats.tstat / sqrt(n);

            fprintf(['%s: F(%d,%d) = %.3f, ', ...
                'p = %.6f, partial eta^2 = %.3f\n'], ...
                contrast_names{p}, ...
                df1, df2, F, p_value, eta_p2);

            %% Store results

            new_row = table( ...
                string(cue_conditions{c}), ...
                distances(d), ...
                string(contrast_names{p}), ...
                n, ...
                mean(contrast_scores), ...
                stats.tstat, ...
                F, df1, df2, ...
                p_value, eta_p2, cohens_dz, ...
                CI(1), CI(2), ...
                'VariableNames', { ...
                'Cue', 'Distance_cm', 'Contrast', ...
                'N', 'MeanContrast', 't', ...
                'F', 'df1', 'df2', ...
                'p', 'PartialEtaSquared', ...
                'Cohens_dz', 'CI_Lower', 'CI_Upper'});

            results = [results; new_row];

        end
    end
end

%% Export results

writetable(results, 'polynomial_contrast_results.csv');

disp(results);

%% Polynomial trend x viewing distance interactions
% Test whether viewing distance modulates the linear
% and quadratic trends separately for each cue condition.

interaction_results = table();

trend_names = {'Linear', 'Quadratic'};

% Identify estimated slant columns
column_names = arrayfun( ...
    @(s) sprintf('estimated_slant_%d_deg', s), ...
    slants, 'UniformOutput', false);

for c = 1:length(cue_conditions)

    %% Load data for both viewing distances

    T90 = readtable(sprintf( ...
        'estimated_slant_%s_90.csv', cue_conditions{c}));

    T180 = readtable(sprintf( ...
        'estimated_slant_%s_180.csv', cue_conditions{c}));

    %% Match participant IDs across viewing distances

    assert(numel(unique(T90.participant_id)) == height(T90), ...
        'Duplicate participant IDs in 90 cm data.');

    assert(numel(unique(T180.participant_id)) == height(T180), ...
        'Duplicate participant IDs in 180 cm data.');

    [~, idx90, idx180] = intersect( ...
        T90.participant_id, T180.participant_id, 'stable');

    Y90 = T90{idx90, column_names};
    Y180 = T180{idx180, column_names};

    %% Retain participants with complete observations

    valid = all(isfinite(Y90), 2) & ...
            all(isfinite(Y180), 2);

    Y90 = Y90(valid,:);
    Y180 = Y180(valid,:);

    n = size(Y90, 1);

    assert(n >= 2, 'Insufficient complete participant pairs.');

    fprintf('\n====================================\n');
    fprintf('Cue condition: %s\n', cue_conditions{c});
    fprintf('====================================\n');

    %% Test linear and quadratic interactions

    for p = 1:2

        % Polynomial contrast scores at each distance
        scores90 = Y90 * contrast_weights(:,p);
        scores180 = Y180 * contrast_weights(:,p);

        % Difference in polynomial trends between distances
        difference = scores180 - scores90;

        %% Paired-samples t-test

        [~, p_value, CI, stats] = ...
            ttest(scores180, scores90);

        % Equivalent interaction F statistic
        F = stats.tstat^2;

        df1 = 1;
        df2 = stats.df;

        % Partial eta squared
        eta_p2 = F / (F + df2);

        % Cohen's dz
        cohens_dz = stats.tstat / sqrt(n);

        %% Display results

        fprintf(['%s Slant x Viewing Distance: ', ...
            'F(%d,%d) = %.3f, p = %.6f, ', ...
            'partial eta^2 = %.3f\n'], ...
            trend_names{p}, ...
            df1, df2, F, p_value, eta_p2);

        %% Store results

        new_row = table( ...
            string(cue_conditions{c}), ...
            string(trend_names{p}), ...
            n, ...
            mean(scores90), ...
            mean(scores180), ...
            mean(difference), ...
            stats.tstat, ...
            F, df1, df2, ...
            p_value, ...
            eta_p2, ...
            cohens_dz, ...
            CI(1), CI(2), ...
            'VariableNames', { ...
            'Cue', ...
            'PolynomialTrend', ...
            'N', ...
            'MeanContrast_90cm', ...
            'MeanContrast_180cm', ...
            'MeanDifference', ...
            't', ...
            'F', ...
            'df1', ...
            'df2', ...
            'p', ...
            'PartialEtaSquared', ...
            'Cohens_dz', ...
            'CI_Lower', ...
            'CI_Upper'});

        interaction_results = ...
            [interaction_results; new_row];

    end
end

%% interaction results

disp(interaction_results);