%—————————————————————————————————————————————————————————————————————————%
% This script uses ('binomial', 'link', 'probit') in glmfit function to 
% analyze data from slant discrimination task, computing slant discrimination 
% threshold and cueweights. 
%—————————————————————————————————————————————————————————————————————————%
clear;

% Initialization and Settings
%subjects = 10;% check out for a single subject first


% uncomment this line to analyze all data
subjects = [6:12, 15:16, 18:20, 22:23, 25, 27:28, 30, 31, 34:37, 39:40];


% Variables Initialization
threshold_con_all = [];
threshold_pert_all = [];
weight_pert_all = [];

condition_names = {'combined-90cm-30°', 'combined-90cm-60°', ...
                    'stereo-90cm-30°', 'stereo-90cm-60°',...
                    'texture-90cm-30°', 'texture-90cm-60°', ...
                    'combined-180cm-30°', 'combined-180cm-60°',...
                    'stereo-180cm-30°', 'stereo-180cm-60°', ...
                    'texture-180cm-30°', 'texture-180cm-60°'}; 
% for plotting probit graph
condition_name = {'90cm-30°', '90cm-60°', ...
                    '180cm-30°', '180cm-60°'}; % for cue conflict condtions
%—————————————————————————————————————————————————————————————————————————%
% Loop Through Subjects To Analyze Data
row = 0;
for sub = subjects
    disp(sub)
    row = row + 1;

    % Initialize Histograms
    phist_con = zeros(12, 80);
    rhist_con = zeros(12, 80);
    phist_pert = zeros(8, 60);
    rhist_pert = zeros(8, 60);

    % Generate Subject String
    if sub < 10
        sub_str = ['00' num2str(sub)];
    else
        sub_str = ['0' num2str(sub)];
    end

    % Load Subject Data
    file = dir([sub_str '*']);
    doc_list = dir([file.name '/*.mat']);
    
    for doc = 1:length(doc_list)
        load([file.name '/' doc_list(doc).name]);
        
        % Determine Day from Filename
        for day_check = 1:4
            day_str = ['day ' num2str(day_check)];
            if regexp(doc_list(doc).name, day_str, 'once')
                day = day_check;
            end
        end
        
        % Determine Viewing Distance
        for dist_check = [90, 180]
            dist_str = num2str(dist_check);
            if regexp(doc_list(doc).name, dist_str, 'once')
                view_dist = dist_check;
            end
        end
        
        % Determine Binocular or Monocular Condition
        bino = ~isempty(regexp(doc_list(doc).name, 'bino', 'once'));
        
        % Determine Block (First or Second)
        first_block = ~isempty(regexp(doc_list(doc).name, '1.mat|2.mat', 'once'));
        if first_block
            col_con = 1:40;
            col_pert = 1:30;
        else
            col_con = 41:80;
            col_pert = 31:60;
        end
        
        % Fill Histograms Based on Conditions
        if bino && view_dist == 90
            phist_con(1:4, col_con) = [disresult{8}{1, 1, 2}; disresult{8}{2, 1, 2}; disresult{8}{1, 2, 2}; disresult{8}{2, 2, 2}];
            rhist_con(1:4, col_con) = [disresult{9}{1, 1, 2}; disresult{9}{2, 1, 2}; disresult{9}{1, 2, 2}; disresult{9}{2, 2, 2}];
            phist_pert(1:4, col_pert) = [disresult{8}{1, 1, 1}; disresult{8}{1, 1, 3}; disresult{8}{2, 1, 1}; disresult{8}{2, 1, 3}];
            rhist_pert(1:4, col_pert) = [disresult{9}{1, 1, 1}; disresult{9}{1, 1, 3}; disresult{9}{2, 1, 1}; disresult{9}{2, 1, 3}];
        elseif bino && view_dist == 180
            phist_con(7:10, col_con) = [disresult{8}{1, 1, 2}; disresult{8}{2, 1, 2}; disresult{8}{1, 2, 2}; disresult{8}{2, 2, 2}];
            rhist_con(7:10, col_con) = [disresult{9}{1, 1, 2}; disresult{9}{2, 1, 2}; disresult{9}{1, 2, 2}; disresult{9}{2, 2, 2}];
            phist_pert(5:8, col_pert) = [disresult{8}{1, 1, 1}; disresult{8}{1, 1, 3}; disresult{8}{2, 1, 1}; disresult{8}{2, 1, 3}];
            rhist_pert(5:8, col_pert) = [disresult{9}{1, 1, 1}; disresult{9}{1, 1, 3}; disresult{9}{2, 1, 1}; disresult{9}{2, 1, 3}];
        elseif ~bino && view_dist == 90
            phist_con(5:6, col_con) = [disresult{8}{1}; disresult{8}{2}];
            rhist_con(5:6, col_con) = [disresult{9}{1}; disresult{9}{2}];
        elseif ~bino && view_dist == 180
            phist_con(11:12, col_con) = [disresult{8}{1}; disresult{8}{2}];
            rhist_con(11:12, col_con) = [disresult{9}{1}; disresult{9}{2}];
        end
    end

    
    % Initialize Threshold
    threshold = zeros(1, size(phist_con, 1));
    weight = zeros(1, size(phist_pert, 1) / 2);
    threshold_pert = zeros(1, size(phist_pert, 1));
    
    % Cue Consistent Analysis
    for cond = 1:size(phist_con, 1)
        comparison = phist_con(cond, :);
        responses = rhist_con(cond, :);
        
        % Group Data by Unique Comparison Slants
        [unique_slants, ~, idx] = unique(comparison);
        num_slants = length(unique_slants);

        correct_counts = accumarray(idx, responses, [num_slants, 1]);
        trial_counts = accumarray(idx, ones(size(responses)), [num_slants, 1]);
        proportion_correct = correct_counts ./ trial_counts; 
        % proportion_correct = accumarray(idx, responses, [], @(x) mean(x));
        
        % Fit Probit Model
        [beta, dev, stats] = glmfit(unique_slants, [correct_counts trial_counts], 'binomial', 'link', 'probit');
%         beta(1): intercept
%         beta(2): slope

        % Calculate threshold
        p_target = 0.84; % 84% correct discriminations. Adjust it if needed.
        z_target = norminv(p_target);
        threshold(cond) = z_target / beta(2);      
        
    
        % Generate smooth psychometric curve
        if length(subjects) < 2 %  avoid trouble when analyzing all subjects
            x_fit = linspace(min(unique_slants), max(unique_slants), 100);
            y_fit = glmval(beta, x_fit, 'probit', 'size', 1);
            
            % Plot the data and fitted curve
            figure;
            scatter(unique_slants, proportion_correct, 'bo', 'filled'); % Data points
            hold on;
            plot(x_fit, y_fit, 'r-', 'LineWidth', 2); % Fitted curve
            xlabel('Comparison Slant (deg)');
            ylabel('Proportion Correct');
            title(sprintf('Probit Psychometric Function Fit - %s', condition_names{cond}));
            legend('Observed Data', 'Probit Fit', 'Location', 'northwest');
            grid on;
            hold off;

        end
       
    end
    % Store results for consistent cue conditions
    threshold_con_all = [threshold_con_all; threshold];
%—————————————————————————————————————————————————————————————————————————%
% phist_con(1,:) = 90cm, 30 deg, combined cue 
% phist_con(2,:) = 90cm, 60 deg, combined cue 
% phist_con(3,:) = 90cm, 30 deg, stereo cue
% phist_con(4,:) = 90cm, 60 deg, stereo cue
% phist_con(5,:) = 90cm, 30 deg, texture cue 
% phist_con(6,:) = 90cm, 60 deg, texture cue 

% phist_con(7,:) = 180cm, 30 deg, combined cue 
% phist_con(8,:) = 180cm, 60 deg, combined cue 
% phist_con(9,:) = 180cm, 30 deg, stereo cue
% phist_con(10,:) = 180cm, 60 deg, stereo cue
% phist_con(11,:) = 180cm, 30 deg, texture cue 
% phist_con(12,:) = 180cm, 60 deg, texture cue 
%—————————————————————————————————————————————————————————————————————————%
% phist_pert(1,:) = 90cm, 30 deg, -5, combined cue 
% phist_pert(2,:) = 90cm, 30 deg, +5, combined cue 
% phist_pert(3,:) = 90cm, 60 deg, -5, combined cue 
% phist_pert(4,:) = 90cm, 60 deg, +5, combined cue 

% phist_pert(5,:) = 180cm, 30 deg, -5, combined cue 
% phist_pert(6,:) = 180cm, 30 deg, +5, combined cue 
% phist_pert(7,:) = 180cm, 60 deg, -5, combined cue 
% phist_pert(8,:) = 180cm, 60 deg, +5, combined cue 
%—————————————————————————————————————————————————————————————————————————%
    % Cue Conflict Analysis
    for cond = 1:2    % condition 1 = 90cm, stereo cue = 30 deg 
                      % condition 2 = 90cm, stereo cue = 60 deg
        % Combine Minus and Plus Conditions
        comparison_pert = [phist_pert(2*cond-1, :),phist_pert(2*cond, :)]; 
        % phist_pert[1:2,:] is 30 deg, 3:4 is 60 deg
        responses_pert = [rhist_pert(2*cond-1, :),rhist_pert(2*cond, :)];  
        
        % Define Texture Perturbation (-5, +5 )
        texture_pert = [-5 .* ones(size(phist_pert(2*cond-1, :))), 5.* ones(size(phist_pert(2*cond, :)))];
        
        % Reshape Data to Column Vectors for glmfit instead of unique slant
        comparison_pert = comparison_pert(:); % Comparison slant values
        texture_pert = texture_pert(:);       % Texture condition
        responses_pert = responses_pert(:);  % Response (correct/incorrect)
        trials_pert = ones(size(responses_pert)); % Each observation is 1 trial
        
        % Design Matrix for GLM (Include Slant and Texture Condition as Predictors)
        X = [comparison_pert, texture_pert]; % Columns: [comparison slant, texture perturbation]
        
        % Fit Probit Model to Original Data
        [beta_pert, ~, ~] = glmfit(X, ...
            [responses_pert trials_pert], 'binomial', 'link', 'probit');

        % Cue Consistent Analysis Again
        comparison_cons = phist_con(cond, :);  % Comparison slants
        responses_cons = rhist_con(cond, :);  % Responses (correct/incorrect)
        
        % Reshape Data to Column Vectors for glmfit instead of unique slant
        comparison_cons = comparison_cons(:); % Slant values as a column vector
        responses_cons = responses_cons(:);   % Response values as a column vector
        trials_cons = ones(size(responses_cons)); % Each observation is one trial
        
        % Fit Probit Model to Raw Data
        [beta_cons, dev, stats] = glmfit(comparison_cons, ...
            [responses_cons trials_cons], 'binomial', 'link', 'probit');

        weight(cond) =  beta_pert(2)/beta_cons(2); 



        if length(subjects) < 2 %  avoid trouble when analyzing all subjects
            % Generate Fitted Values
            x_range = linspace(min(comparison_cons), max(comparison_cons), 100); % Fine grid of comparison slants
            fitted_probabilities = glmval(beta_cons, x_range, 'probit'); % Compute fitted probabilities
            
            % Plot Data and Model
            figure;
            hold on;
            % Scatter Raw Data
            scatter(comparison_cons, responses_cons, 'o', 'MarkerEdgeColor', 'b', 'DisplayName', 'Observed Data');
            % Plot Fitted Curve
            plot(x_range, fitted_probabilities, 'r-', 'LineWidth', 2, 'DisplayName', 'Fitted Probit Model');
            hold off;
            
            % Add Labels and Legend
            xlabel('Comparison Slants');
            ylabel('Probability of Correct Response');
            title(sprintf('Probit Psychometric Function Fit - %s', condition_name{cond}));
            legend('Location', 'best');
            grid on;
        end
       
        
    end

%—————————————————————————————————————————————————————————————————————————%
    for cond = 3:4    % condition 3 = 180cm, stereo cue = 30 deg 
                      % condition 4 = 180cm, stereo cue = 60 deg

        % Combine Minus and Plus Conditions
        comparison_pert = [phist_pert(2*cond-1, :),phist_pert(2*cond, :)]; 
        % phist_pert[1:2,:] is 30 deg, 3:4 is 60 deg
        responses_pert = [rhist_pert(2*cond-1, :),rhist_pert(2*cond, :)];  
        
        % Define Texture Perturbation (-5 = 0, +5 = 1)
        texture_pert = [zeros(size(phist_pert(2*cond-1, :))), ones(size(phist_pert(2*cond, :)))];
        
        % Reshape Data to Column Vectors for glmfit instead of unique slant
        comparison_pert = comparison_pert(:); % Comparison slant values
        texture_pert = texture_pert(:);       % Texture condition
        responses_pert = responses_pert(:);  % Response (correct/incorrect)
        trials_pert = ones(size(responses_pert)); % Each observation is 1 trial
        
        % Design Matrix for GLM (Include Slant and Texture Condition as Predictors)
        X = [comparison_pert, texture_pert]; % Columns: [comparison slant, texture condition]
        
        % Fit Probit Model to Original Data
        [beta_pert, ~, ~] = glmfit(X, ...
            [responses_pert trials_pert], 'binomial', 'link', 'probit');


       % Cue Consistent Analysis Again
        comparison_cons = phist_con(cond+4, :);  % Comparison slants
        responses_cons = rhist_con(cond+4, :);  % Responses (correct/incorrect)
        
        % Reshape Data to Column Vectors for glmfit instead of unique slant
        comparison_cons = comparison_cons(:); % Slant values as a column vector
        responses_cons = responses_cons(:);   % Response values as a column vector
        trials_cons = ones(size(responses_cons)); % Each observation is one trial
        
        % Fit Probit Model to Raw Data
        [beta_cons, dev, stats] = glmfit(comparison_cons, ...
            [responses_cons trials_cons], 'binomial', 'link', 'probit');
        
        if length(subjects) < 2 %  avoid trouble when analyzing all subjects
            % Generate Fitted Values
            x_range = linspace(min(comparison_cons), max(comparison_cons), 100); % Fine grid of comparison slants
            fitted_probabilities = glmval(beta_cons, x_range, 'probit'); % Compute fitted probabilities
            
            % Plot Data and Model
            figure;
            hold on;
            % Scatter Raw Data
            scatter(comparison_cons, responses_cons, 'o', 'MarkerEdgeColor', 'b', 'DisplayName', 'Observed Data');
            % Plot Fitted Curve
            plot(x_range, fitted_probabilities, 'r-', 'LineWidth', 2, 'DisplayName', 'Fitted Probit Model');
            hold off;
            
            % Add Labels and Legend
            xlabel('Comparison Slants');
            ylabel('Probability of Correct Response');
            title(sprintf('Probit Psychometric Function Fit - %s', condition_name{cond}));
            legend('Location', 'best');
            grid on;
        end
        weight(cond) =  beta_pert(2)/beta_cons(2); 
    end
    
    % Store results for conflict cue conditions
    % threshold_pert_all = [threshold_pert_all; threshold_pert];
    weight_pert_all = [weight_pert_all; weight];
    weight_pert_all = 1./weight_pert_all;
%—————————————————————————————————————————————————————————————————————————%
%         % Analyze minus condition
%         comparison_minus = phist_pert(cond * 2 - 1, :);
%         responses_minus = rhist_pert(cond * 2 - 1, :);
%         
%         % Group Data by Unique Comparison Slants
%         [unique_slants, ~, idx] = unique(comparison_minus);
%         num_slants = length(unique_slants);
%         correct_counts = accumarray(idx, responses_minus, [num_slants, 1]);
%         trial_counts = accumarray(idx, ones(size(responses_minus)), [num_slants, 1]);
%         
%         % Fit Probit Model
%         [beta, ~, ~] = glmfit(unique_slants, [correct_counts trial_counts], 'binomial', 'link', 'probit');
%         
%         p_target = 0.84; % 84% correct discriminations. adjust it if needed.
%         z_target = norminv(p_target);
% 
%         threshold(cond) = (z_target - beta(1)) / beta(2);    
%         bias_minus = beta(1);% Intercept (bias) for the minus condition
% 
%         % plus condition
%         comparison_plus = phist_pert(cond * 2, :);
%         responses_plus = rhist_pert(cond * 2, :);
%         
%         % Group Data by Unique Comparison Slants
%         [unique_slants, ~, idx] = unique(comparison_plus);
%         num_slants = length(unique_slants);
%         correct_counts = accumarray(idx, responses_plus, [num_slants, 1]);
%         trial_counts = accumarray(idx, ones(size(responses_plus)), [num_slants, 1]);
%         
%         % Fit Probit Model
%         [beta, dev, stats] = glmfit(unique_slants, [correct_counts trial_counts], 'binomial', 'link', 'probit');
%         bias_plus = beta(1);% Intercept (bias) for the plus condition
%—————————————————————————————————————————————————————————————————————————%
end

%% plot threshold 
figure;
for i = 1: size(threshold_con_all,1)
    
    plot(threshold_con_all(i,:), 'o-', 'LineWidth', 2, 'MarkerSize', 6);
    hold on;
end
condition_names = {'com-90-30°', 'com-90-60°', ...
                    'ste-90-30°', 'ste-90-60°',...
                    'tex-90-30°', 'tex-90-60°', ...
                    'com-180-30°', 'com-180-60°',...
                    'ste-180-30°', 'ste-180-60°', ...
                    'tex-180-30°', 'tex-180-60°'};
% Custom x-axis labels
num_conditions = 12;
% Set x-axis properties
xticks(1:num_conditions);  % Set x-ticks to match the number of conditions
xticklabels(condition_names(1:num_conditions));

ylabel('Threshold');
ytickformat("degrees");
% ylim([0 60]);
title('Threshold Across Subjects');
legend('show');
grid on;
hold off;
%% plot cue weights  ***Cueweight。。。***
figure;
for i = 1: size(weight_pert_all,1)
    
    plot(weight_pert_all(i,:), 'o-', 'LineWidth', 2, 'MarkerSize', 6);
    hold on;
end
condition_names = {'com-90-30°', 'com-90-60°', ...
                    'com-180-30°', 'com-180-60°'};
% Custom x-axis labels
num_conditions = 4;
% Set x-axis properties
xticks(1:num_conditions);  % Set x-ticks to match the number of conditions
xticklabels(condition_names(1:num_conditions));

ylabel('cueweight');
% ylim([0 60]);
title('Cueweight Across Subjects');
legend('show');
grid on;
hold off;
%%
%     % bino_only
%     rhist_short_dist_low_slant_bino_only(row,:) = rhist_con(3,:);
%     phist_short_dist_low_slant_bino_only(row,:) = phist_con(3,:);
%     rhist_short_dist_high_slant_bino_only(row,:) = rhist_con(4,:);
%     phist_short_dist_high_slant_bino_only(row,:) = phist_con(4,:);
%     rhist_long_dist_low_slant_bino_only(row,:) = rhist_con(9,:);
%     phist_long_dist_low_slant_bino_only(row,:) = phist_con(9,:);
%     rhist_long_dist_high_slant_bino_only(row,:) = rhist_con(10,:);
%     phist_long_dist_high_slant_bino_only(row,:) = phist_con(10,:);
%     % mono_only
%     rhist_short_dist_low_slant_mono_only(row,:) = rhist_con(5,:);
%     phist_short_dist_low_slant_mono_only(row,:) = phist_con(5,:);
%     rhist_short_dist_high_slant_mono_only(row,:) = rhist_con(6,:);
%     phist_short_dist_high_slant_mono_only(row,:) = phist_con(6,:);
%     rhist_long_dist_low_slant_mono_only(row,:) = rhist_con(11,:);
%     phist_long_dist_low_slant_mono_only(row,:) = phist_con(11,:);
%     rhist_long_dist_high_slant_mono_only(row,:) = rhist_con(12,:);
%     phist_long_dist_high_slant_mono_only(row,:) = phist_con(12,:);
%     % cue combined
%     rhist_short_dist_low_slant(row,:) = [rhist_con(1,:) rhist_pert(1,:) rhist_pert(2,:)];
%     phist_short_dist_low_slant(row,:) = [phist_con(1,:) phist_pert(1,:) phist_pert(2,:)];
%     rhist_short_dist_high_slant(row,:) = [rhist_con(2,:) rhist_pert(3,:) rhist_pert(4,:)];
%     phist_short_dist_high_slant(row,:) = [phist_con(2,:) phist_pert(3,:) phist_pert(4,:)];
%     rhist_long_dist_low_slant(row,:) = [rhist_con(7,:) rhist_pert(5,:) rhist_pert(6,:)];
%     phist_long_dist_low_slant(row,:) = [phist_con(7,:) phist_pert(5,:) phist_pert(6,:)];
%     rhist_long_dist_high_slant(row,:) = [rhist_con(8,:) rhist_pert(7,:) rhist_pert(8,:)];
%     phist_long_dist_high_slant(row,:) = [phist_con(8,:) phist_pert(7,:) phist_pert(8,:)];
    

