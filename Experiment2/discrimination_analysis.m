clear;
bino_long_all = [];
bino_short_all  = [];
mono_long_all  = [];
mono_short_all  = [];
subjects = [1:17, 19:29, 31:34];
for sub = subjects
    disp(sub)
    if sub<10
        sub_str = ['00' num2str(sub)];
    else
        sub_str = ['0' num2str(sub)];
    end
    file = dir([sub_str '*']);
    doc_list = dir([file.name '/*.mat']);
    for doc = 1:length(doc_list)
        load([file.name '/' doc_list(doc).name]);
        for day_check = 1:4
            day_str =['day ' num2str(day_check)];
            if regexp(doc_list(doc).name,day_str,'once')
                day = day_check;
            end
        end
        for dist_check = [90 180]
            dist_str = num2str(dist_check);
            if regexp(doc_list(doc).name,dist_str,'once')
                view_dist = dist_check;
            end
        end
        if regexp(doc_list(doc).name,'bino','once')
            bino = 1;
        else
            bino = 0;
        end
        if regexp(doc_list(doc).name,'1.mat','once') 
            first_block = true;
        elseif  regexp(doc_list(doc).name,'2.mat','once')
            first_block = true;
        else
            first_block = false;
        end
        data_temp = [repmat(sub,[size(disresult{11},1) 1]) disresult{11}];
        data_temp = [data_temp(:,1:4) zeros(size(data_temp,1),1) data_temp(:,5:end)];
        if bino
            for slant = [30 60]
                slantNo = slant/30;
                for texture = [1 2]
                    if texture == 1
                        perturb_check = [-5 0 5];
                    else
                        perturb_check = 0;
                    end
                    for perturb = perturb_check
                        perturbNo = perturb/5+2;
                        ind = data_temp(:,2) == slant & data_temp(:,3) == texture...
                            & data_temp(:,4) == perturb;
                        data_temp(ind,5) = disresult{8}{slantNo,texture,perturbNo}';
                    end
                end
            end
            if view_dist == 90
                bino_short_all = [bino_short_all;data_temp];
            elseif view_dist == 180
                bino_long_all = [bino_long_all;data_temp];
            end
        else
            data_temp(:,4) = 0;
            for slant = [30 60]
                slantNo = slant/30;
                ind = data_temp(:,2) == slant;
                data_temp(ind,5) = disresult{8}{slantNo}';
            end

            if view_dist == 90
                mono_short_all = [mono_short_all;data_temp];
            elseif view_dist == 180
                mono_long_all = [mono_long_all;data_temp];
            end
        end
    end
end

VarNames = {'sub','slant','tex','perturb','slant_delta','dist_delta','tex_scale','resp','RT','order'};
bino_short_all = array2table(bino_short_all);
bino_long_all = array2table(bino_long_all);
mono_short_all = array2table(mono_short_all);
mono_long_all = array2table(mono_long_all);

bino_short_all.Properties.VariableNames(:)=VarNames ;
bino_long_all.Properties.VariableNames(:)=VarNames ;
mono_short_all.Properties.VariableNames(:)=VarNames ;
mono_long_all.Properties.VariableNames(:)=VarNames ;

cue_consistent_threshold = []; % stereo and texture cue-combined condition
bino_only_threshold = [];% stereo only condition
mono_only_threshold = [];% texture only condition
cue_weight = [];% cue weights
row = 0;
for sub = subjects
    row = row + 1;
    col = 0;
    for dist = [0 1]
        for slant = [30 60]
            col = col + 1;
            if ~dist
                % cue consistent
                data = bino_short_all((bino_short_all.sub == sub & bino_short_all.tex == 1 & bino_short_all.slant == slant & bino_short_all.perturb==0),:);
                model = fitglme(data,'resp ~ slant_delta+dist_delta','Distribution','Binomial','Link','probit','FitMethod','Laplace');
                
                
                cue_consistent_threshold(row,col)=1./model.Coefficients.Estimate(2);

                slope_temp = model.Coefficients.Estimate(2);
                data = bino_short_all((bino_short_all.sub == sub & bino_short_all.tex == 2 & bino_short_all.slant == slant & bino_short_all.perturb==0),:);
                model = fitglme(data,'resp ~ slant_delta+dist_delta','Distribution','Binomial','Link','probit','FitMethod','Laplace');
                bino_only_threshold(row,col)=1./model.Coefficients.Estimate(2);
                data = mono_short_all((mono_short_all.sub == sub & mono_short_all.slant == slant),:);
                model = fitglme(data,'resp ~ slant_delta+dist_delta','Distribution','Binomial','Link','probit','FitMethod','Laplace');
                mono_only_threshold(row,col)=1./model.Coefficients.Estimate(2);
                data = bino_short_all((bino_short_all.sub == sub & bino_short_all.tex == 1 & bino_short_all.slant == slant),:);
                model = fitglme(data,'resp ~ slant_delta+dist_delta+perturb','Distribution','Binomial','Link','probit','FitMethod','Laplace');
                cue_weight(row,col) = -model.Coefficients.Estimate(2)./slope_temp; % IV ranked by alphabet
            elseif dist
                data = bino_long_all((bino_long_all.sub == sub & bino_long_all.tex == 1 & bino_long_all.slant == slant & bino_long_all.perturb==0),:);
                model = fitglme(data,'resp ~ slant_delta+dist_delta','Distribution','Binomial','Link','probit','FitMethod','Laplace');
                cue_consistent_threshold(row,col)=1./model.Coefficients.Estimate(2);
                slope_temp = model.Coefficients.Estimate(2);
                data = bino_long_all((bino_long_all.sub == sub & bino_long_all.tex == 2 & bino_long_all.slant == slant & bino_long_all.perturb==0),:);
                model = fitglme(data,'resp ~ slant_delta+dist_delta','Distribution','Binomial','Link','probit','FitMethod','Laplace');
                bino_only_threshold(row,col)=1./model.Coefficients.Estimate(2);
                data = mono_long_all((mono_long_all.sub == sub & mono_long_all.slant == slant),:);
                model = fitglme(data,'resp ~ slant_delta+dist_delta','Distribution','Binomial','Link','probit','FitMethod','Laplace');
                mono_only_threshold(row,col)=1./model.Coefficients.Estimate(2);
                data = bino_long_all((bino_long_all.sub == sub & bino_long_all.tex == 1 & bino_long_all.slant == slant),:);
                model = fitglme(data,'resp ~ slant_delta+dist_delta+perturb','Distribution','Binomial','Link','probit','FitMethod','Laplace');
                cue_weight(row,col) = -model.Coefficients.Estimate(2)./slope_temp;
            end
        end
    end
end

%% Plot discrimination thresholds by cue condition

thresholds = {mono_only_threshold, ...
              bino_only_threshold, ...
              cue_consistent_threshold};

cue_labels = {'Texture only', 'Stereo only', 'Combined cues'};

% Colors for short and long viewing distances
colors = [0.00 0.45 0.74;
          0.85 0.33 0.10];

figure('Color', 'w', 'Position', [100 100 1100 400]);

tiledlayout(1, 3, 'TileSpacing', 'compact', ...
    'Padding', 'compact');

for c = 1:3

    data = thresholds{c};

    % Calculate mean and SEM across participants
    M = mean(data, 1, 'omitnan');
    SEM = std(data, 0, 1, 'omitnan') ...
        ./ sqrt(sum(~isnan(data), 1));

    % Rows: 30 and 60 deg
    % Columns: short and long viewing distances
    M = reshape(M, 2, 2);
    SEM = reshape(SEM, 2, 2);

    ax(c) = nexttile;
    hold on;

    % Grouped bar plot
    b = bar(M, 'grouped');

    for d = 1:2

        b(d).FaceColor = colors(d,:);
        b(d).EdgeColor = 'none';

        % Add error bars
        errorbar(b(d).XEndPoints, M(:,d), SEM(:,d), ...
            'k', 'LineStyle', 'none', ...
            'LineWidth', 1.5, 'CapSize', 8, ...
            'HandleVisibility', 'off');

    end

    xticks([1 2]);
    xticklabels({'30°', '60°'});

    xlabel('Simulated slant');
    title(cue_labels{c});

    if c == 1
        ylabel('Discrimination threshold (deg)');
    end

    if c == 3
        legend(b, {'Short distance', 'Long distance'}, ...
            'Location', 'best', 'Box', 'off');
    end

    set(gca, 'FontSize', 14, ...
        'LineWidth', 1.2, 'TickDir', 'out');

    box off;

end

% Use identical y-axis limits across all subplots
linkaxes(ax, 'y');


% results_with_conflict_bino_short_low = fitglme(bino_short_all((bino_short_all.tex == 1 & bino_short_all.slant == 30),:),...
%     'resp ~ slant_delta+perturb+(1|sub)','Distribution','Binomial','Link','probit','FitMethod','Laplace');
% results_without_conflict_bino_short_low = fitglme(bino_short_all((bino_short_all.tex == 1 & bino_short_all.slant == 30 & bino_short_all.perturb==0),:),...
%     'resp ~ slant_delta+(1|sub)','Distribution','Binomial','Link','probit','FitMethod','Laplace');
% results_with_conflict_bino_short_high = fitglme(bino_short_all((bino_short_all.tex == 1 & bino_short_all.slant == 60),:),...
%     'resp ~ slant_delta+perturb+(1|sub)','Distribution','Binomial','Link','probit','FitMethod','Laplace');
% results_without_conflict_bino_short_high = fitglme(bino_short_all((bino_short_all.tex == 1 & bino_short_all.slant == 60 & bino_short_all.perturb==0),:),...
%     'resp ~ slant_delta+(1|sub)','Distribution','Binomial','Link','probit','FitMethod','Laplace');
% 

% Plot cue weights

% Calculate mean and SEM across participants
M = mean(cue_weight, 1, 'omitnan');

SEM = std(cue_weight, 0, 1, 'omitnan') ...
    ./ sqrt(sum(~isnan(cue_weight), 1));

% Rows: slant (30 and 60 deg)
% Columns: viewing distance (short and long)
M = reshape(M, 2, 2);
SEM = reshape(SEM, 2, 2);

colors = [0.00 0.45 0.74;
          0.85 0.33 0.10];

figure('Color', 'w', 'Position', [100 100 500 400]);

hold on;

% Grouped bar plot
b = bar(M, 'grouped');

for d = 1:2

    b(d).FaceColor = colors(d,:);
    b(d).EdgeColor = 'none';

    % Add error bars
    errorbar(b(d).XEndPoints, M(:,d), SEM(:,d), ...
        'k', 'LineStyle', 'none', ...
        'LineWidth', 1.5, 'CapSize', 8, ...
        'HandleVisibility', 'off');

end


xticks([1 2]);
xticklabels({'30°', '60°'});

xlabel('Simulated slant');
ylabel('Cue weight');

legend(b, {'Short distance', 'Long distance'}, ...
    'Location', 'best', 'Box', 'off');

set(gca, 'FontSize', 14, ...
    'LineWidth', 1.2, 'TickDir', 'out');

box off;
%% model comparison


data = [bino_short_all(bino_short_all.tex == 1,:);bino_long_all(bino_long_all.tex == 1,:)];
equation15 = fitglme(data,'resp ~ slant_delta+perturb+dist_delta','Distribution','Binomial','Link','probit','FitMethod','Laplace');
equation13 = fitglme(data,'resp ~ slant_delta+perturb','Distribution','Binomial','Link','probit','FitMethod','Laplace');

compare(equation15,equation13)
modelComparison = compare(equation15,equation13);
% Extract deviance for each model
deviance_equation15 = -2 * equation15.LogLikelihood;
deviance_equation13 = -2 * equation13.LogLikelihood;

% Extract the chi-square statistic and p-value from the comparison
chi2Stat = modelComparison.LRStat(2);
pValue = modelComparison.pValue(2);

% Display the results
fprintf('Model Comparison Results:\n');
fprintf('-------------------------\n');
fprintf('Model\t\tDeviance\n');
fprintf('equation 15\t\t%.2f\n', deviance_equation15);
fprintf('equation 13\t\t%.2f\n', deviance_equation13);
fprintf('\n');
fprintf('Chi-square Statistic: %.2f\n', chi2Stat);
fprintf('p-Value: %.4f\n', pValue);





