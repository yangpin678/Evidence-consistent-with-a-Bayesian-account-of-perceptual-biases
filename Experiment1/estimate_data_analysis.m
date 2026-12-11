%% data extraction
% This script consists of analysis of slant estimates results, computations of
% perceptual gain, cue weights analysis, and the hlm analysis of observed
% perceptual gain & predicted gain.
%%
clear;
close all;

script_dir = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(script_dir, '..', 'PAL')));
wfun = 'huber';

subjects = [6:12,15:16,18:20,22:23,25,27:28,30,31,34:37,39:40];
row = 0;
calib_all = [];
data_all = [];
for sub = subjects
    row = row + 1;
    if sub<10
        sub_str = ['00' num2str(sub)];
    else
        sub_str = ['0' num2str(sub)];
    end
    file = dir([sub_str '*']);
    doc_list = dir([file.name '/*.txt']);
    disp([sub length(doc_list)])

    for doc = 1:length(doc_list)
        data = textread([file.name '/' doc_list(doc).name ]);
        if regexp(doc_list(doc).name,'calib','once')
            IsCalib = 1;
        else
            IsCalib = 0;
            if regexp(doc_list(doc).name,'mono','once')
                bino = 0;
            elseif regexp(doc_list(doc).name,'bino','once')
                bino = 1;
            end
        end
        if regexp(doc_list(doc).name,'90','once')
            dist = 90;
        elseif regexp(doc_list(doc).name,'180','once')
            dist = 180;
        end
        for day_check = 1:5
            day_str =['day ' num2str(day_check)];
            if regexp(doc_list(doc).name,day_str,'once');
                day = day_check;
            end
        end
        if IsCalib
            trial_info = [sub dist day];
            trial_info = repmat(trial_info,[size(data,1),1]);
            calib_all = [calib_all; [trial_info data]];
        else
            trial_info = [sub bino dist day];
            trial_info = repmat(trial_info,[size(data,1),1]);
            data_all = [data_all; [trial_info data]];
        end
    end
end

% rough analysis
check_calib = true;
corrected = true; % true for using calibration data

% calib
if check_calib
    calib_mean = zeros(12,10,2); 
    count_dist = 0;
    for dist = [90 180]
        count_dist = count_dist + 1;
        row = 0;
        for sub = subjects
            row = row + 1;
            col = 0;
            for slant = 0:10:90
                col = col+1;
                ind = calib_all(:,1)==sub & calib_all(:,2)==dist & calib_all(:,7)==slant;
                calib_mean(row,col,count_dist) = hlmed(calib_all(ind,20)-30);
            end
        end
    end
    figure()
    title('calibration check');
    hold on;
    errorbar(0:10:90,mean(calib_mean(:,:,1)),std(calib_mean(:,:,1))/size(calib_mean,1)^.5,'b-s')
    errorbar(0:10:90,mean(calib_mean(:,:,2)),std(calib_mean(:,:,2))/size(calib_mean,1)^.5,'r-s')
end

% correction by calibration data
if corrected
    WFUN = 'huber';
    slant_new = zeros(size(data_all,1),1);
    B_all = [];
    for sub = subjects
        ind = (calib_all(:,1)== sub)&(calib_all(:,7) > 0 & calib_all(:,7) < 90);
        B = robustfit(calib_all(ind,7),calib_all(ind,20),WFUN);
        ind = (data_all(:,1)==sub);
        slant_new(ind) = (data_all(ind,21)-B(1))./B(2);
        B_all = [B_all; B'];
    end
else
    slant_new = data_all(:,21)-30;
end

% bino_consistent / bino_only /mono only
l = length(subjects);
bino_con_mean = zeros(l,8,2); 
bino_only_mean = zeros(l,8,2); 
mono_only_mean = zeros(l,8,2); 
count_dist = 0;
for dist = [90 180]
    count_dist = count_dist + 1;
    row = 0;
    for sub = subjects
        row = row + 1;
        col = 0;
        for slant = 0:10:70
            col = col+1;
            ind = data_all(:,1)==sub & data_all(:,2)==1 & data_all(:,3)==dist & data_all(:,8)==slant & data_all(:,8)==data_all(:,9) & data_all(:,5)==1 ;
            bino_con_mean(row,col,count_dist) = hlmed(slant_new(ind));
            ind = data_all(:,1)==sub & data_all(:,2)==1 & data_all(:,3)==dist & data_all(:,8)==slant & data_all(:,8)==data_all(:,9) & data_all(:,5)==2 ;
            bino_only_mean(row,col,count_dist) = hlmed(slant_new(ind));
            ind = data_all(:,1)==sub & data_all(:,2)==0 & data_all(:,3)==dist & data_all(:,8)==slant & data_all(:,8)==data_all(:,9) & data_all(:,5)==1 ;
            mono_only_mean(row,col,count_dist) = hlmed(slant_new(ind));
        end
    end
end

data =[data_all(:,1:9) slant_new];
ind = data_all(:,8)==data_all(:,9);% cues consistent condition

data_1 = data(ind,:);
ind_mono = data_1(:,2)==0; % column 2 is mono index, 0=mono, 1=bino

% texture only condition
mono_all = data_1(ind_mono,:); 
ind_180 =  mono_all(:,3)==180; % long distance condition
ind_90 = mono_all(:,3)==90; % short distance condition
mono_90 = mono_all(ind_90,:);
mono_180 = mono_all(ind_180,:);

% texture and stereo condition  (cue-consistent)
ind_com = data_1(:,5)==1 & data_1(:,2)==1;% 1 =has texture
com_all = data_1(ind_com,:);
ind_180 =  com_all(:,3)==180;
ind_90 = com_all(:,3)==90;
com_90 = com_all(ind_90,:);
com_180 = com_all(ind_180,:);

% stereo only condition
ind_bino = data_1(:,5)==2 & data_1(:,2) == 1;%1 =has texture, 2=without texture
bino_all = data_1(ind_bino,:);
ind_180 =  bino_all(:,3)==180;
ind_90 = bino_all(:,3)==90;
bino_90 = bino_all(ind_90,:);
bino_180 = bino_all(ind_180,:);


%% cue conflict 
l = length(subjects);
cue_conflict_mean = zeros(l,2,2); 
count_dist = 0;
for dist = [90 180]
    count_dist = count_dist + 1;
    row = 0;
    for sub = subjects
        row = row + 1;
        col = 0;
        for slant = [30 60]
            col = col+1;
            ind = data_all(:,1)==sub & data_all(:,2)==1 & data_all(:,3)==dist & data_all(:,8)==slant & data_all(:,8)~=data_all(:,9) & data_all(:,5)==1 ;
            cue_conflict_mean(row,col,count_dist) = hlmed(slant_new(ind));
        end
    end
end

data =[data_all(:,1:9) slant_new];
ind_conflict = data_all(:,8)~=data_all(:,9);% cues consistent condition
data_2 = data(ind_conflict,:);
%ind_conflict = data_1(:,2)==0; % column 2 is mono index, 0=mono, 1=bino

% texture only condition
conflict_all = data_2; 
ind_180 =  conflict_all(:,3)==180; % long distance condition
ind_90 = conflict_all(:,3)==90; % short distance condition
conflict_90 = conflict_all(ind_90,:);
conflict_180 = conflict_all(ind_180,:);

%%
% xlswrite('conflict_180.xlsx', conflict_180);
% xlswrite('conflict_90.xlsx', conflict_90);
% xlswrite('com_180.xlsx', com_180);
% xlswrite('com_90.xlsx', com_90);
% xlswrite('mono_180.xlsx', mono_180);
% xlswrite('mono_90.xlsx', mono_90);
% xlswrite('bino_180.xlsx', bino_180);
% xlswrite('bino_90.xlsx', bino_90);
%% plot
y_limit = [-20, 100];
figure();
title('Texture Only');
hold on;
% Scatter plot for mono_180 with jitter
scatter(mono_180(:,9) + (rand(length(mono_180(:,9)),1) - 0.5) * 2, mono_180(:,10), 'b', 'DisplayName', '180');
% Scatter plot for mono_90 with jitter
scatter(mono_90(:,9) + (rand(length(mono_90(:,9)),1) - 0.5) * 2, mono_90(:,10), 'r', 'DisplayName', '90');
% Compute mean for each slant in mono_180
unique_slants_180 = unique(mono_180(:,9)); % Unique slant values
mean_values_180 = arrayfun(@(slant) mean(mono_180(mono_180(:,9) == slant, 10)), unique_slants_180);
% Compute mean for each slant in mono_90
unique_slants_90 = unique(mono_90(:,9));
mean_values_90 = arrayfun(@(slant) mean(mono_90(mono_90(:,9) == slant, 10)), unique_slants_90);
% Plot mean line for mono_180
plot(unique_slants_180, mean_values_180, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Mean180');
% Plot mean line for mono_90
plot(unique_slants_90, mean_values_90, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Mean90');
% Add labels and legend
xlabel('Slant');
ylabel('estimate');
ylim(y_limit);
legend;
hold off;

% texture and stereo
figure();
title('Texture & Stereo');
hold on;
% Scatter plot for com_180 with jitter
scatter(com_180(:,9) + (rand(length(com_180(:,9)),1) - 0.5) * 2, com_180(:,10), 'b', 'DisplayName', 'com\_180');
% Scatter plot for com_90 with jitter
scatter(com_90(:,9) + (rand(length(com_90(:,9)),1) - 0.5) * 2, com_90(:,10), 'r', 'DisplayName', 'com\_90');
% Compute mean for each slant in com_180
unique_slants_180 = unique(com_180(:,9)); % Unique slant values
mean_values_180 = arrayfun(@(slant) mean(com_180(com_180(:,9) == slant, 10)), unique_slants_180);
% Compute mean for each slant in com_90
unique_slants_90 = unique(com_90(:,9));
mean_values_90 = arrayfun(@(slant) mean(com_90(com_90(:,9) == slant, 10)), unique_slants_90);
% Plot mean line for com_180
plot(unique_slants_180, mean_values_180, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Mean com\_180');
% Plot mean line for com_90
plot(unique_slants_90, mean_values_90, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Mean com\_90');
% Add labels and legend
xlabel('Slant');
ylabel('estimate');
ylim(y_limit);
hold off;


% stereo only
figure();
title('Stereo Only');
hold on;
% Scatter plot for bino_180 with jitter
scatter(bino_180(:,9) + (rand(length(bino_180(:,9)),1) - 0.5) * 2, bino_180(:,10), 'b', 'DisplayName', 'bino\_180');
% Scatter plot for bino_90 with jitter
scatter(bino_90(:,9) + (rand(length(bino_90(:,9)),1) - 0.5) * 2, bino_90(:,10), 'r', 'DisplayName', 'bino\_90');
% Compute mean for each slant in bino_180
unique_slants_180 = unique(bino_180(:,9)); % Unique slant values for bino_180
mean_values_180 = arrayfun(@(slant) mean(bino_180(bino_180(:,9) == slant, 10)), unique_slants_180);
% Compute mean for each slant in bino_90
unique_slants_90 = unique(bino_90(:,9)); % Unique slant values for bino_90
mean_values_90 = arrayfun(@(slant) mean(bino_90(bino_90(:,9) == slant, 10)), unique_slants_90);
% Plot mean line for bino_180
plot(unique_slants_180, mean_values_180, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Mean bino\_180');
% Plot mean line for bino_90
plot(unique_slants_90, mean_values_90, 'r-', 'LineWidth', 1.5, 'DisplayName', 'Mean bino\_90');
% Add labels and legend
xlabel('Slant');
ylabel('estimate');
ylim(y_limit);
hold off;

%% average data for every viewing condition. 
% conditions : 
% 1-2: texture only- 90cm/180cm
% 3-4: stereo only - 90cm/180cm
% 5-6: stereo+texture - 90cm/180cm

subjects = [6:12,15:16,18:20,22:23,25,27:28,30,31,34:37,39:40];
slant = 0:10:70;

%1. Texture only 180
texture_180 = cell(1, max(subjects)); % Preallocate cell array
for i = subjects
    texture_180{i} = zeros(length(slant), size(mono_180, 2)); % Preallocate sub-matrix for each subject
    for s = 1:length(slant)
        j = slant(s); % Extract the slant value
        ind = find(mono_180(:,1) == i & mono_180(:,8) == j); % Find matching rows
        if ~isempty(ind)
            data = mean(mono_180(ind,:), 1); % Compute mean along rows
            texture_180{i}(s, :) = data; % Assign to the correct position
        end
    end
end
concatenated_mono_180 = []; % Initialize an empty matrix
for i = 1:numel(texture_180)
    if ~isempty(texture_180{i}) % Check if the cell is not empty
        concatenated_mono_180 = [concatenated_mono_180; texture_180{i}]; % Append vertically
    end
end

%2. Texture only 90
texture_90 = cell(1, max(subjects)); % Preallocate cell array
for i = subjects
    texture_90{i} = zeros(length(slant), size(mono_90, 2)); % Preallocate sub-matrix for each subject
    for s = 1:length(slant)
        j = slant(s); % Extract the slant value
        ind = find(mono_90(:,1) == i & mono_90(:,8) == j); % Find matching rows
        if ~isempty(ind)
            data = mean(mono_90(ind,:), 1); % Compute mean along rows
            texture_90{i}(s, :) = data; % Assign to the correct position
        end
    end
end
concatenated_mono_90 = []; % Initialize an empty matrix
for i = 1:numel(texture_90)
    if ~isempty(texture_90{i}) % Check if the cell is not empty
        concatenated_mono_90 = [concatenated_mono_90; texture_90{i}]; % Append vertically
    end
end

%3. stereo only 180
stereo_180 = cell(1, max(subjects)); % Preallocate cell array
for i = subjects
    stereo_180{i} = zeros(length(slant), size(bino_180, 2)); % Preallocate sub-matrix for each subject
    for s = 1:length(slant)
        j = slant(s); % Extract the slant value
        ind = find(bino_180(:,1) == i & bino_180(:,8) == j); % Find matching rows for bino_180
        if ~isempty(ind)
            data = mean(bino_180(ind,:), 1); % Compute mean along rows
            stereo_180{i}(s, :) = data; % Assign to the correct position
        end
    end
end
concatenated_bino_180 = []; % Initialize an empty matrix
for i = 1:numel(stereo_180)
    if ~isempty(stereo_180{i}) % Check if the cell is not empty
        concatenated_bino_180 = [concatenated_bino_180; stereo_180{i}]; % Append vertically
    end
end

%4. stereo only 90
stereo_90 = cell(1, max(subjects)); % Preallocate cell array
for i = subjects
    stereo_90{i} = zeros(length(slant), size(bino_90, 2)); % Preallocate sub-matrix for each subject
    for s = 1:length(slant)
        j = slant(s); % Extract the slant value
        ind = find(bino_90(:,1) == i & bino_90(:,8) == j); % Find matching rows for bino_90
        if ~isempty(ind)
            data = mean(bino_90(ind,:), 1); % Compute mean along rows
            stereo_90{i}(s, :) = data; % Assign to the correct position
        end
    end
end

concatenated_bino_90 = []; % Initialize an empty matrix
for i = 1:numel(stereo_90)
    if ~isempty(stereo_90{i}) % Check if the cell is not empty
        concatenated_bino_90 = [concatenated_bino_90; stereo_90{i}]; % Append vertically
    end
end

%5. stereo+texture 180
both_180 = cell(1, max(subjects)); % Preallocate cell array
for i = subjects
    both_180{i} = zeros(length(slant), size(com_180, 2)); % Preallocate sub-matrix for each subject
    for s = 1:length(slant)
        j = slant(s); % Extract the slant value
        ind = find(com_180(:,1) == i & com_180(:,8) == j); % Find matching rows for com_180
        if ~isempty(ind)
            data = mean(com_180(ind,:), 1); % Compute mean along rows
            both_180{i}(s, :) = data; % Assign to the correct position
        end
    end
end
concatenated_com_180 = []; % Initialize an empty matrix
for i = 1:numel(both_180)
    if ~isempty(both_180{i}) % Check if the cell is not empty
        concatenated_com_180 = [concatenated_com_180; both_180{i}]; % Append vertically
    end
end

%6. stereo+texture 90
both_90 = cell(1, max(subjects)); % Preallocate cell array
for i = subjects
    both_90{i} = zeros(length(slant), size(com_90, 2)); % Preallocate sub-matrix for each subject
    for s = 1:length(slant)
        j = slant(s); % Extract the slant value
        ind = find(com_90(:,1) == i & com_90(:,8) == j); % Find matching rows for com_90
        if ~isempty(ind)
            data = mean(com_90(ind,:), 1); % Compute mean along rows
            both_90{i}(s, :) = data; % Assign to the correct position
        end
    end
end
% Concatenate com_90 into a single matrix
concatenated_com_90 = []; % Initialize an empty matrix
for i = 1:numel(both_90)
    if ~isempty(both_90{i}) % Check if the cell is not empty
        concatenated_com_90 = [concatenated_com_90; both_90{i}]; % Append vertically
    end
end



%% perceptual gain computations

% texture only 180
subjects = [6:12,15:16,18:20,22:23,25,27:28,30,31,34:37,39:40];
slant = 0:10:70;

pg_mono_180 = []; % Initialize empty array for results

for i = subjects % Loop through all subjects
    pg_subject = 0; % Start with 0 for the current subject
    
    for s = 2:length(slant) % Start at 2 to avoid out-of-bounds error
        current_slant = slant(s);
        base_slant = slant(1);
        
        % Find indices for current and previous slant values
        current_index = find(concatenated_mono_180(:,1) == i & concatenated_mono_180(:,8) == current_slant);
        previous_index = find(concatenated_mono_180(:,1) == i & concatenated_mono_180(:,8) == base_slant);
        
        
        pg = (concatenated_mono_180(current_index,10) - concatenated_mono_180(previous_index,10)) / current_slant;
        pg_subject = [pg_subject; pg]; % Append pg to the current subject's list
        
    end
    
    pg_mono_180 = [pg_mono_180; pg_subject]; % Append the subject's pg values (including 0) to pg_all
end
% texture only 90
pg_mono_90 = [];
for i = subjects % Loop through all subjects
    pg_subject = 0; % Start with 0 for the current subject
    
    for s = 2:length(slant) % Start at 2 to avoid out-of-bounds error
        current_slant = slant(s);
        base_slant = slant(1);
        
        % Find indices for current and previous slant values
        current_index = find(concatenated_mono_90(:,1) == i & concatenated_mono_90(:,8) == current_slant);
        previous_index = find(concatenated_mono_90(:,1) == i & concatenated_mono_90(:,8) == base_slant);
        
        if ~isempty(current_index) && ~isempty(previous_index)
            % Calculate pg value
            pg = (concatenated_mono_90(current_index,10) - concatenated_mono_90(previous_index,10)) / current_slant;
            pg_subject = [pg_subject; pg]; % Append pg to the current subject's list
        end
    end

    pg_mono_90 = [pg_mono_90; pg_subject]; % Append the subject's pg values (including 0) to pg_all
end

% stereo only 180

pg_bino_180 = []; % Initialize empty array for results
for i = subjects % Loop through all subjects
    pg_subject = 0; % Start with 0 for the current subject
    
    for s = 2:length(slant) % Start at 2 to avoid out-of-bounds error
        current_slant = slant(s);
        base_slant = slant(1);
        
        % Find indices for current and previous slant values
        current_index = find(concatenated_bino_180(:,1) == i & concatenated_bino_180(:,8) == current_slant);
        previous_index = find(concatenated_bino_180(:,1) == i & concatenated_bino_180(:,8) == base_slant);
        
        if ~isempty(current_index) && ~isempty(previous_index)
            % Calculate pg value
            pg = (concatenated_bino_180(current_index,10) - concatenated_bino_180(previous_index,10)) / current_slant;
            pg_subject = [pg_subject; pg]; % Append pg to the current subject's list
        end
    end
    pg_bino_180 = [pg_bino_180; pg_subject]; % Append the subject's pg values (including 0) to pg_all
end

% stereo only 90
pg_bino_90 = [];
for i = subjects % Loop through all subjects
    pg_subject = 0; % Start with 0 for the current subject
    
    for s = 2:length(slant) % Start at 2 to avoid out-of-bounds error
        current_slant = slant(s);
        base_slant = slant(1);
        
        % Find indices for current and previous slant values
        current_index = find(concatenated_bino_90(:,1) == i & concatenated_bino_90(:,8) == current_slant);
        previous_index = find(concatenated_bino_90(:,1) == i & concatenated_bino_90(:,8) == base_slant);
        
        if ~isempty(current_index) && ~isempty(previous_index)
            % Calculate pg value
            pg = (concatenated_bino_90(current_index,10) - concatenated_bino_90(previous_index,10)) / current_slant;
            pg_subject = [pg_subject; pg]; % Append pg to the current subject's list
        end
    end
    
    pg_bino_90 = [pg_bino_90; pg_subject]; % Append the subject's pg values (including 0) to pg_all
end


% texture + stereo180
pg_com_180 = []; % Initialize empty array for results

for i = subjects % Loop through all subjects
    pg_subject = 0; % Start with 0 for the current subject
    
    for s = 2:length(slant) % Start at 2 to avoid out-of-bounds error
        current_slant = slant(s);
        base_slant = slant(1);
        
        % Find indices for current and previous slant values
        current_index = find(concatenated_com_180(:,1) == i & concatenated_com_180(:,8) == current_slant);
        previous_index = find(concatenated_com_180(:,1) == i & concatenated_com_180(:,8) == base_slant);
        
        if ~isempty(current_index) && ~isempty(previous_index)
            % Calculate pg value
            pg = (concatenated_com_180(current_index,10) - concatenated_com_180(previous_index,10)) / current_slant;
            pg_subject = [pg_subject; pg]; % Append pg to the current subject's list
        end
    end
    
    pg_com_180 = [pg_com_180; pg_subject]; % Append the subject's pg values (including 0) to pg_all
end
% texture + stereo90
pg_com_90 = [];
for i = subjects % Loop through all subjects
    pg_subject = 0; % Start with 0 for the current subject
    
    for s = 2:length(slant) % Start at 2 to avoid out-of-bounds error
        current_slant = slant(s);
        base_slant = slant(1);
        
        % Find indices for current and previous slant values
        current_index = find(concatenated_com_90(:,1) == i & concatenated_com_90(:,8) == current_slant);
        previous_index = find(concatenated_com_90(:,1) == i & concatenated_com_90(:,8) == base_slant);
        
        if ~isempty(current_index) && ~isempty(previous_index)
            % Calculate pg value
            pg = (concatenated_com_90(current_index,10) - concatenated_com_90(previous_index,10)) / current_slant;
            pg_subject = [pg_subject; pg]; % Append pg to the current subject's list
        end
    end
    
    pg_com_90 = [pg_com_90; pg_subject]; % Append the subject's pg values (including 0) to pg_all
end

%% re-structure data into 25 (subjects) * 8 (slants) representation for every viewing condition
% conditions : 
% 1-2: texture only - 90cm/180cm
% 3-4: stereo only - 90cm/180cm
% 5-6: stereo+texture - 90cm/180cm

%1. texture only 180
% Extract the estimated slant and perceptual gain
estimated_slant = concatenated_mono_180(:, 10);
perceptual_gain = pg_mono_180;

% Determine the number of rows (chunks of 8 numbers)
num_chunks = ceil(length(estimated_slant) / 8);
% Preallocate a matrix to store transposed chunks
mean_estimated_slant_mono180 = NaN(num_chunks, 8);
mean_perceptual_gain_mono180 = NaN(num_chunks, 8);% Pad with NaN for uneven chunks
for i = 1:num_chunks
    % Calculate the indices for the current chunk
    start_idx = (i - 1) * 8 + 1;
    end_idx = min(i * 8, length(estimated_slant)); % Handle last chunk if less than 8 numbers
    
    % Extract and transpose the chunk
    chunk1 = estimated_slant(start_idx:end_idx)';
    chunk2 = perceptual_gain(start_idx:end_idx)';
    % Store the transposed chunk
    mean_estimated_slant_mono180(i, 1:length(chunk1)) = chunk1;
    mean_perceptual_gain_mono180(i, 1:length(chunk2)) = chunk2;
    
end
%2. texture only 90
% Extract the estimated slant and perceptual gain
estimated_slant = concatenated_mono_90(:, 10);
perceptual_gain = pg_mono_90;

% Determine the number of rows (chunks of 8 numbers)
num_chunks = ceil(length(estimated_slant) / 8);
% Preallocate a matrix to store transposed chunks
mean_estimated_slant_mono90 = NaN(num_chunks, 8);
mean_perceptual_gain_mono90 = NaN(num_chunks, 8);% Pad with NaN for uneven chunks
for i = 1:num_chunks
    % Calculate the indices for the current chunk
    start_idx = (i - 1) * 8 + 1;
    end_idx = min(i * 8, length(estimated_slant)); % Handle last chunk if less than 8 numbers
    
    % Extract and transpose the chunk
    chunk1 = estimated_slant(start_idx:end_idx)';
    chunk2 = perceptual_gain(start_idx:end_idx)';
    % Store the transposed chunk
    mean_estimated_slant_mono90(i, 1:length(chunk1)) = chunk1;
    mean_perceptual_gain_mono90(i, 1:length(chunk2)) = chunk2;
    
end
%
%3. stereo only 180
% Extract the estimated slant and perceptual gain
estimated_slant = concatenated_bino_180(:, 10);
perceptual_gain = pg_bino_180;

% Determine the number of rows (chunks of 8 numbers)
num_chunks = ceil(length(estimated_slant) / 8);
% Preallocate a matrix to store transposed chunks
mean_estimated_slant_bino180 = NaN(num_chunks, 8);
mean_perceptual_gain_bino180 = NaN(num_chunks, 8);% Pad with NaN for uneven chunks
for i = 1:num_chunks
    % Calculate the indices for the current chunk
    start_idx = (i - 1) * 8 + 1;
    end_idx = min(i * 8, length(estimated_slant)); % Handle last chunk if less than 8 numbers
    
    % Extract and transpose the chunk
    chunk1 = estimated_slant(start_idx:end_idx)';
    chunk2 = perceptual_gain(start_idx:end_idx)';
    % Store the transposed chunk
    mean_estimated_slant_bino180(i, 1:length(chunk1)) = chunk1;
    mean_perceptual_gain_bino180(i, 1:length(chunk2)) = chunk2;
    
end

%4. stereo only 90
% Extract the estimated slant and perceptual gain
estimated_slant = concatenated_bino_90(:, 10);
perceptual_gain = pg_bino_90;

% Determine the number of rows (chunks of 8 numbers)
num_chunks = ceil(length(estimated_slant) / 8);
% Preallocate a matrix to store transposed chunks
mean_estimated_slant_bino90 = NaN(num_chunks, 8);
mean_perceptual_gain_bino90 = NaN(num_chunks, 8);% Pad with NaN for uneven chunks
for i = 1:num_chunks
    % Calculate the indices for the current chunk
    start_idx = (i - 1) * 8 + 1;
    end_idx = min(i * 8, length(estimated_slant)); % Handle last chunk if less than 8 numbers
    
    % Extract and transpose the chunk
    chunk1 = estimated_slant(start_idx:end_idx)';
    chunk2 = perceptual_gain(start_idx:end_idx)';
    % Store the transposed chunk
    mean_estimated_slant_bino90(i, 1:length(chunk1)) = chunk1;
    mean_perceptual_gain_bino90(i, 1:length(chunk2)) = chunk2;
    
end

%5. stereo+texture 180
% Extract the estimated slant and perceptual gain
estimated_slant = concatenated_com_180(:, 10);
perceptual_gain = pg_com_180;

% Determine the number of rows (chunks of 8 numbers)
num_chunks = ceil(length(estimated_slant) / 8);
% Preallocate a matrix to store transposed chunks
mean_estimated_slant_com180 = NaN(num_chunks, 8);
mean_perceptual_gain_com180 = NaN(num_chunks, 8);% Pad with NaN for uneven chunks
for i = 1:num_chunks
    % Calculate the indices for the current chunk
    start_idx = (i - 1) * 8 + 1;
    end_idx = min(i * 8, length(estimated_slant)); % Handle last chunk if less than 8 numbers
    
    % Extract and transpose the chunk
    chunk1 = estimated_slant(start_idx:end_idx)';
    chunk2 = perceptual_gain(start_idx:end_idx)';
    % Store the transposed chunk
    mean_estimated_slant_com180(i, 1:length(chunk1)) = chunk1;
    mean_perceptual_gain_com180(i, 1:length(chunk2)) = chunk2;
    
end

%6. stereo+texture 90
% Extract the estimated slant and perceptual gain
estimated_slant = concatenated_com_90(:, 10);
perceptual_gain = pg_com_90;

% Determine the number of rows (chunks of 8 numbers)
num_chunks = ceil(length(estimated_slant) / 8);
% Preallocate a matrix to store transposed chunks
mean_estimated_slant_com90 = NaN(num_chunks, 8);
mean_perceptual_gain_com90 = NaN(num_chunks, 8);% Pad with NaN for uneven chunks
for i = 1:num_chunks
    % Calculate the indices for the current chunk
    start_idx = (i - 1) * 8 + 1;
    end_idx = min(i * 8, length(estimated_slant)); % Handle last chunk if less than 8 numbers
    
    % Extract and transpose the chunk
    chunk1 = estimated_slant(start_idx:end_idx)';
    chunk2 = perceptual_gain(start_idx:end_idx)';
    % Store the transposed chunk
    mean_estimated_slant_com90(i, 1:length(chunk1)) = chunk1;
    mean_perceptual_gain_com90(i, 1:length(chunk2)) = chunk2;
    
end

% plot slant estimation and perceptual gain

% Plot each condition for every subject (estimated slant)
% plot_lines(mean_estimated_slant_mono180, slant, 'Texture Only - 180cm');
% plot_lines(mean_estimated_slant_mono90, slant, 'Texture Only - 90cm');
% plot_lines(mean_estimated_slant_bino180, slant, 'Stereo Only - 180cm');
% plot_lines(mean_estimated_slant_bino90, slant, 'Stereo Only - 90cm');
% plot_lines(mean_estimated_slant_com180, slant, 'Stereo + Texture - 180cm');
% plot_lines(mean_estimated_slant_com90, slant, 'Stereo + Texture - 90cm');
% Plot estimated slant by cue condition

data90 = {mean_estimated_slant_mono90, ...
          mean_estimated_slant_bino90, ...
          mean_estimated_slant_com90};

data180 = {mean_estimated_slant_mono180, ...
           mean_estimated_slant_bino180, ...
           mean_estimated_slant_com180};

cue_labels = {'Texture only', 'Stereo only', 'Combined cues'};

colors = [0.00 0.45 0.74;
          0.85 0.33 0.10];

figure('Color', 'w', 'Position', [100 100 1200 400]);

tiledlayout(1, 3, 'TileSpacing', 'compact', ...
    'Padding', 'compact');

for c = 1:3

    ax(c) = nexttile;
    hold on;

    % Calculate mean and SEM for 90 cm
    M90 = mean(data90{c}, 1, 'omitnan');
    SEM90 = std(data90{c}, 0, 1, 'omitnan') ...
        ./ sqrt(sum(~isnan(data90{c}), 1));

    % Calculate mean and SEM for 180 cm
    M180 = mean(data180{c}, 1, 'omitnan');
    SEM180 = std(data180{c}, 0, 1, 'omitnan') ...
        ./ sqrt(sum(~isnan(data180{c}), 1));

    % Identity line: veridical perception
    plot([0 90], [0 90], '--k', ...
        'LineWidth', 1.2, ...
        'HandleVisibility', 'off');

    % Plot 90 cm condition
    h1 = errorbar(slant, M90, SEM90, '-o', ...
        'Color', colors(1,:), ...
        'MarkerFaceColor', colors(1,:), ...
        'MarkerSize', 7, ...
        'LineWidth', 1.8, ...
        'CapSize', 6);

    % Plot 180 cm condition
    h2 = errorbar(slant, M180, SEM180, '-s', ...
        'Color', colors(2,:), ...
        'MarkerFaceColor', colors(2,:), ...
        'MarkerSize', 7, ...
        'LineWidth', 1.8, ...
        'CapSize', 6);

    xlabel('Simulated slant (deg)');
    title(cue_labels{c});

    if c == 1
        ylabel('Estimated slant (deg)');
    end

    if c == 3
        legend([h1 h2], {'90 cm', '180 cm'}, ...
            'Location', 'northwest', 'Box', 'off');
    end

    xlim([0 90]);
    ylim([0 90]);

    xticks(0:15:90);
    yticks(0:15:90);

    axis square;

    set(gca, 'FontSize', 14, ...
        'LineWidth', 1.2, 'TickDir', 'out');

    box off;

end

% Link axes across cue conditions
linkaxes(ax, 'xy');

% Export figure
exportgraphics(gcf, 'Estimated_slant.pdf', ...
    'ContentType', 'vector');
%% plot perceptual gain
% plot_lines(mean_perceptual_gain_mono180, slant, 'Texture Only - 180cm');
% plot_lines(mean_perceptual_gain_mono90, slant, 'Texture Only - 90cm');
% plot_lines(mean_perceptual_gain_bino180, slant, 'Stereo Only - 180cm');
% plot_lines(mean_perceptual_gain_bino90, slant, 'Stereo Only - 90cm');
% plot_lines(mean_perceptual_gain_com180, slant, 'Stereo + Texture - 180cm');
% plot_lines(mean_perceptual_gain_com90, slant, 'Stereo + Texture - 90cm');
%% Plot perceptual gain by cue condition

data90 = {mean_perceptual_gain_mono90, ...
          mean_perceptual_gain_bino90, ...
          mean_perceptual_gain_com90};

data180 = {mean_perceptual_gain_mono180, ...
           mean_perceptual_gain_bino180, ...
           mean_perceptual_gain_com180};

cue_labels = {'Texture only', 'Stereo only', 'Combined cues'};

colors = [0.00 0.45 0.74;
          0.85 0.33 0.10];

figure('Color', 'w', 'Position', [100 100 1200 400]);

tiledlayout(1, 3, 'TileSpacing', 'compact', ...
    'Padding', 'compact');

for c = 1:3

    ax(c) = nexttile;
    hold on;

    % Calculate mean and SEM for 90 cm
    M90 = mean(data90{c}, 1, 'omitnan');
    SEM90 = std(data90{c}, 0, 1, 'omitnan') ...
        ./ sqrt(sum(~isnan(data90{c}), 1));

    % Calculate mean and SEM for 180 cm
    M180 = mean(data180{c}, 1, 'omitnan');
    SEM180 = std(data180{c}, 0, 1, 'omitnan') ...
        ./ sqrt(sum(~isnan(data180{c}), 1));

    % Reference line: unity gain
    yline(1, '--k', 'LineWidth', 1.2, ...
        'HandleVisibility', 'off');

    % Plot 90 cm condition
    h1 = errorbar(slant, M90, SEM90, '-o', ...
        'Color', colors(1,:), ...
        'MarkerFaceColor', colors(1,:), ...
        'MarkerSize', 7, ...
        'LineWidth', 1.8, ...
        'CapSize', 6);

    % Plot 180 cm condition
    h2 = errorbar(slant, M180, SEM180, '-s', ...
        'Color', colors(2,:), ...
        'MarkerFaceColor', colors(2,:), ...
        'MarkerSize', 7, ...
        'LineWidth', 1.8, ...
        'CapSize', 6);

    xlabel('Simulated slant (deg)');
    title(cue_labels{c});

    if c == 1
        ylabel('Perceptual gain');
    end

    if c == 3
        legend([h1 h2], {'90 cm', '180 cm'}, ...
            'Location', 'best', 'Box', 'off');
    end

    xlim([10 90]);
    xticks(0:15:90);

    axis square;

    set(gca, 'FontSize', 14, ...
        'LineWidth', 1.2, 'TickDir', 'out');

    box off;

end

% Use identical axis limits across all subplots
linkaxes(ax, 'xy');


%% cue weights computations from slant estimation task

% cue weight analysis
l = length(subjects);
weight_all = zeros(l,4);
count = 0;
for subj = subjects
    count = count + 1;
    col = 0;
    for view_dist = [90 180]
        for base_slant = [30 60]
            col = col + 1;
            % consistent
            ind = (data_all(:,1)==subj)&(data_all(:,2)==1)&(data_all(:,3)==view_dist) & (data_all(:,8)>=base_slant-10) & (data_all(:,8)<=base_slant+10) & (data_all(:,9)==data_all(:,8)); 
            slope_int = robustfit(data_all(ind,8),slant_new(ind),wfun);
           
            % pert
            ind = (data_all(:,1)==subj)&(data_all(:,2)==1)&(data_all(:,3)==view_dist) & (data_all(:,8)==base_slant);      
            slope_pert = robustfit(data_all(ind,9),slant_new(ind),wfun);
            

            weight_all(count,col) = slope_pert(2)/slope_int(2);
        end
    end
end
%%
%% Plot cue weights by slant and viewing distance

% Calculate mean and SEM across participants
M = mean(weight_all, 1, 'omitnan');

SEM = std(weight_all, 0, 1, 'omitnan') ...
    ./ sqrt(sum(~isnan(weight_all), 1));

% Rows: 30 and 60 deg
% Columns: 90 and 180 cm
M = reshape(M, 2, 2);
SEM = reshape(SEM, 2, 2);

% Colors consistent with previous figures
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

% Reference line indicating equal cue weighting
yline(0.5, '--k', 'LineWidth', 1.2, ...
    'HandleVisibility', 'off');

xticks([1 2]);
xticklabels({'30°', '60°'});

xlabel('Simulated slant');
ylabel('Cue weight');

legend(b, {'90 cm', '180 cm'}, ...
    'Location', 'best', 'Box', 'off');

set(gca, 'FontSize', 14, ...
    'LineWidth', 1.2, 'TickDir', 'out');

box off;

% Export figure
exportgraphics(gcf, 'Cue_weights.pdf', ...
    'ContentType', 'vector');
%% predicted gain and observed gain

% Predicted gain vs. observed gain by cue condition and distance

load('data_hlm_probit.mat');

sigma_0 = 20;

tbl.gain_pre = sigma_0.^2 ./ ...
    (sigma_0.^2 + tbl.threshold.^2);

% Identify cue conditions
idx_mono = tbl.stereo == 0 & tbl.texture == 1;
idx_bino = tbl.stereo == 1 & tbl.texture == 0;
idx_com  = tbl.stereo == 1 & tbl.texture == 1;

cue_idx = {idx_mono, idx_bino, idx_com};

cue_labels = {'Texture only', 'Stereo only', 'Combined cues'};
dist_labels = {'90 cm', '180 cm'};

% Colors and marker shapes
colors = [0.85 0.33 0.10;
          0.00 0.45 0.74;
          0.20 0.20 0.20];

markers = {'o', 's', '^'};

figure('Color', 'w', 'Position', [100 100 600 600]);
hold on;

h = gobjects(6,1);
labels = cell(6,1);

k = 0;

for c = 1:3
    for d = 0:1

        k = k + 1;

        % Select cue condition and viewing distance
        idx = cue_idx{c} & tbl.dist == d;

        if d == 0
            % Short distance: filled markers
            facecolor = colors(c,:);
        else
            % Long distance: open markers
            facecolor = 'none';
        end

        h(k) = scatter(tbl.gain_pre(idx), ...
            tbl.percept_gain(idx), ...
            45, markers{c}, ...
            'MarkerEdgeColor', colors(c,:), ...
            'MarkerFaceColor', facecolor, ...
            'LineWidth', 1.2, ...
            'MarkerFaceAlpha', 0.6);

        labels{k} = sprintf('%s - %s', ...
            cue_labels{c}, dist_labels{d+1});

    end
end

% Identity line
plot([0 1], [0 1], 'k--', ...
    'LineWidth', 1.5, ...
    'HandleVisibility', 'off');

xlabel('Bayesian-predicted perceptual gain');
ylabel('Observed perceptual gain');

legend(h, labels, 'Location', 'best', 'Box', 'off');

axis square;

set(gca, 'FontSize', 14, ...
    'LineWidth', 1.2, 'TickDir', 'out');

box off;
%% fitlme

base_model_fml = 'percept_gain ~ dist+slant+stereo+texture+(1|sub)';
base_model_2_fml = 'percept_gain ~ gain_pre+(1|sub)';
alt_model_fml = 'percept_gain ~ dist+slant+stereo+texture+threshold+(1|sub)';
alt_model_2_fml = 'percept_gain ~ dist+slant+stereo+texture+gain_pre+(1|sub)';
base_model = fitlme(tbl,base_model_fml);
base_model_2 = fitlme(tbl,base_model_2_fml);
alt_model = fitlme(tbl,alt_model_fml);
alt_model_2 = fitlme(tbl,alt_model_2_fml);
compare(base_model,alt_model,'CheckNesting',true)
compare(base_model_2,alt_model_2,'CheckNesting',true)

%% fitglme

base_model_fml = 'percept_gain ~ dist+slant+stereo+texture+(1|sub)';
base_model_2_fml = 'percept_gain ~ gain_pre+(1|sub)';
alt_model_fml = 'percept_gain ~ dist+slant+stereo+texture+threshold+(1|sub)';
alt_model_2_fml = 'percept_gain ~ dist+slant+stereo+texture+gain_pre+(1|sub)';
base_model = fitglme(tbl,base_model_fml);
base_model_2 = fitglme(tbl,base_model_2_fml);
alt_model = fitglme(tbl,alt_model_fml);
alt_model_2 = fitglme(tbl,alt_model_2_fml);
compare(base_model,alt_model,'CheckNesting',true)
compare(base_model_2,alt_model_2,'CheckNesting',true)
%%
model_10_fml = 'percept_gain ~ gain_pre + (1|sub)';           % Model 10: Random intercept
model_11_fml = 'percept_gain ~ gain_pre + (gain_pre|sub)';   % Model 11: Random slope and intercept

% Fit Models
model_10 = fitlme(tbl, model_10_fml); % Fit Model 10
model_11 = fitlme(tbl, model_11_fml); % Fit Model 11

% Compare Models
compare(model_10, model_11, 'CheckNesting', true)
% Compute Deviance
deviance_10 = -2 * model_10.LogLikelihood; % Deviance for Model 10
deviance_11 = -2 * model_11.LogLikelihood; % Deviance for Model 11
deviance_diff = deviance_10 - deviance_11;
% Display Results
fprintf('Deviance for Model 10: %.4f\n', deviance_10);
fprintf('Deviance for Model 11: %.4f\n', deviance_11);
df = model_11.DFE - model_10.DFE; % Degrees of freedom difference
p_value = chi2cdf(deviance_diff, df, 'upper'); % p-value for the test
fprintf('Likelihood Ratio Test p-value: %.4f\n', p_value);
% deviance 
deviance_diff = deviance_10 - deviance_11;

% df
df = model_11.DFE - model_10.DFE; % 

% deviance_diff
fprintf('deviance_diff: %.4f\n', deviance_diff);
fprintf('df: %d\n', df);
%%
% Plotting function
function plot_lines(data, slants, title_text)
    figure;
    hold on;
    for i = 1:size(data, 1) % Iterate over subjects
        plot(slants, data(i, :), '-o', 'LineWidth', 1);
    end
    hold off;
    title(title_text, 'FontSize', 14);
    xlabel('Slant (degrees)', 'FontSize', 12);
    ylabel('Response Value', 'FontSize', 12);
    grid on;
    legend(arrayfun(@(x) sprintf('Subject %d', x), 1:size(data, 1), 'UniformOutput', false), 'Location', 'BestOutside');
end



















