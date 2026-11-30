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

% results_with_conflict_bino_short_low = fitglme(bino_short_all((bino_short_all.tex == 1 & bino_short_all.slant == 30),:),...
%     'resp ~ slant_delta+perturb+(1|sub)','Distribution','Binomial','Link','probit','FitMethod','Laplace');
% results_without_conflict_bino_short_low = fitglme(bino_short_all((bino_short_all.tex == 1 & bino_short_all.slant == 30 & bino_short_all.perturb==0),:),...
%     'resp ~ slant_delta+(1|sub)','Distribution','Binomial','Link','probit','FitMethod','Laplace');
% results_with_conflict_bino_short_high = fitglme(bino_short_all((bino_short_all.tex == 1 & bino_short_all.slant == 60),:),...
%     'resp ~ slant_delta+perturb+(1|sub)','Distribution','Binomial','Link','probit','FitMethod','Laplace');
% results_without_conflict_bino_short_high = fitglme(bino_short_all((bino_short_all.tex == 1 & bino_short_all.slant == 60 & bino_short_all.perturb==0),:),...
%     'resp ~ slant_delta+(1|sub)','Distribution','Binomial','Link','probit','FitMethod','Laplace');
% 
%% 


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





