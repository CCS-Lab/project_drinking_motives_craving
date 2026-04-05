%% Yonsei two-step project (gPPI analysis)
% v1: dur as stim_dur = 1;rt_dur = 0.1;
clear all; clc  % clear workspace and console

%% version.
version = 'a_food_motion_each_movie';

%% add path and prepare for parallel processing on server
addpath('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_spm/1stLevel')
addpath(genpath('/usr/local/matlab_toolbox/spm12'));
addpath(genpath('/usr/local/matlab_toolbox/myFunc'));

addpath(genpath('/data2/project_alcohol_dtx/BIDS_total/derivatives/fmriprep'))

%parpool(4) % use ? cores in parallel

%% extract all subjects' subject list in 'tmp_folders'
subj_list_path = '/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/subject_list/neural_subj_list_NOTreversed_N31.csv';
df_neural = readtable(subj_list_path);
subj_list_neural = df_neural.subjID;
subj_list = cell(1, length(subj_list_neural));
subj_list(1:length(subj_list)) = cellstr(subj_list_neural);

%% input arguments for running a 1st-lvel ccsl_spm code...
% root_path, glm_name, subjID, session, events, TR, deriv, mthresh, smoothing, skip_smoothing, skip_zipping, movereg_names

% root_path: root path of a dataset.
% fmriprepped files will be in .../root_path/derivatives/fmriprep
% event files will be in
% .../root_path/sub-xxx/ses-yy/func/
root_path = '/data2/project_alcohol_dtx/BIDS_total';
event_path = '/data2/project_alcohol_dtx/movie_watching_preprocess/';

addpath(genpath(event_path));

% glm_name: spm_glm2 --> two PMs & mthresh=0.8, spm_glm2_v2 --> mthresh=0.2,
% spm_glm2_v3 --> with ccsl_general...
glm_name = ['glm_spm_ccsl_N', num2str(length(subj_list)), '_', version];
taskname = 'MOVIE';


% session: session (visit) number, which should be an integer (e.g., 1)
session = 1;
TR = 2;
deriv = [0 0]; % temporal & dispersion derivatives (e.g., deriv = [0 0])
mthresh = 0.8; % treshold for brain acvitation (e.g., mtresh = 0.8 #SPM default)
smoothing = [8 8 8]; % spatial smoothing in mm (e.g., smoothing = [8 8 8])
skip_smoothing = 1;
skip_unzip = 1;  % skip unzipping if there's files! 
% movereg_names: column names of 6 movement regressors in the tsv file
movereg_names = {'trans_x', 'trans_y', 'trans_z', 'rot_x', 'rot_y', 'rot_z'};

% stim_dur = 1;
% rt_dur = 0.1;
% provide each glm's t-test contrast manually...
% no support for other glm yet...
% movie watching, contrast for each movie 
% Run1: 7 movies + 4 control blocks + pmod onset & 5 pmod +  6 motions (23)
% Run2: 8 movies + 4 control blocks + pmod onset & 5 pmod +  6 motions (24)


contrasts{1}.name = 'movie_order_1';
contrasts{1}.convec = [1 0 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0     0 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0];

contrasts{2}.name = 'movie_order_3';
contrasts{2}.convec = [0 1 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0     0 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0];

contrasts{3}.name = 'movie_order_4';
contrasts{3}.convec = [0 0 1 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0     0 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0];

contrasts{4}.name = 'movie_order_5';
contrasts{4}.convec = [0 0 0 1 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0     0 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0];

contrasts{5}.name = 'movie_order_7';
contrasts{5}.convec = [0 0 0 0 1   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0     0 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0];

contrasts{6}.name = 'movie_order_9';
contrasts{6}.convec = [0 0 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0     1 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0];

contrasts{7}.name = 'movie_order_10';
contrasts{7}.convec = [0 0 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0     0 1 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0];

contrasts{8}.name = 'movie_order_11';
contrasts{8}.convec = [0 0 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0     0 0 1 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0];

contrasts{9}.name = 'movie_order_14';
contrasts{9}.convec = [0 0 0 0 0   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0     0 0 0 1   0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0];


%% build 'events' for all subjects
for i = 1:length(subj_list)
    subjID = subj_list{i};
    
    %% go to the path containing each subject's *.tsv files
    % No need to change this cell for each study
    regressor_name = 'food_motion';
    tsv_path = fullfile(event_path, subjID);
    
    event_files = dir(fullfile(tsv_path, ['*_food_motion.tsv']));  % all event tsv files
    num_runs = length(event_files);  % number of runs
    
    %% construct events 1 - alcohol
    % modify this cell for each study
    for rIdx = 1:num_runs
        % each *.tsv file contains 23 columns
        
        fid = fopen(fullfile(tsv_path, event_files(rIdx).name));
        tmp_event = textscan(fid, '%f %f %s %f', 'HeaderLines', 1);
        
        % %% Read columns of use 
        alc_onset = tmp_event{1}; %onset
        alc_dur = tmp_event{2}; % duration
        
        movie_order = tmp_event{4};
        
        movie_list = unique(movie_order);
        if rIdx == 1
            movie_list_run1 = movie_list;
        else
            movie_list_run2 = movie_list;
        end
        
        movie_num = length(movie_list);
        
        for m = 1:movie_num
        % column (regressor) 1,2,3
            actual_order = movie_list(m);
            events{i}{rIdx}{m}.name = ['movie_order_' num2str(actual_order)];
            idx_of_the_movie = find(movie_order == actual_order);
            onset_of_the_movie = alc_onset(idx_of_the_movie);
            dur_of_the_movie = alc_dur(idx_of_the_movie); 
            
            
            events{i}{rIdx}{m}.onset = onset_of_the_movie;  % stimulus onset of this movie
            events{i}{rIdx}{m}.duration = dur_of_the_movie; % stimulus duration of this movie
            events{i}{rIdx}{m}.pmod = struct('name', {}, 'param', {}, 'poly', {});
        end
    end
    
    
    %% construct events 3 - others 
    event_files = dir(fullfile(tsv_path, ['*_events.tsv']));  % all event tsv files
    num_runs = length(event_files);  % number of runs
    
    % modify this cell for each study
    for rIdx = 1:num_runs
        % each *.tsv file contains 23 columns
        
        if rIdx == 1
            mov_len = 5;
            movie_list = movie_list_run1;
        end
        
        if rIdx == 2
            mov_len = 4;
            movie_list = movie_list_run2;
        end
        
        
        fid = fopen(fullfile(tsv_path, event_files(rIdx).name));
        tmp_event = textscan(fid, '%s %f    %f %f %f   %f %f  %f %f   %f %f %f %f   %f %f %f %f', 'HeaderLines', 1);
        
        % %% Read columns of use 
        movie_order = tmp_event{2};
        
        instruction_onset = tmp_event{3};
        instruction_dur = tmp_event{4};  
        selected_instruction_onset = instruction_onset(ismember(movie_order, movie_list));
        selected_instruction_dur = instruction_dur(ismember(movie_order, movie_list));

        fixation_onset = tmp_event{6};
        fixation_dur = tmp_event{7};  
        selected_fixation_onset = fixation_onset(ismember(movie_order, movie_list));
        selected_fixation_dur = fixation_dur(ismember(movie_order, movie_list));
        
        
        Q_craving_onset = tmp_event{10};
        Q_craving_dur = tmp_event{11};  
        selected_Q_craving_onset = Q_craving_onset(ismember(movie_order, movie_list));
        selected_Q_craving_dur = Q_craving_dur(ismember(movie_order, movie_list));

        Q_self_onset = tmp_event{14};
        Q_self_dur = tmp_event{15};  
        selected_Q_self_onset = Q_self_onset(ismember(movie_order, movie_list));
        selected_Q_self_dur = Q_self_dur(ismember(movie_order, movie_list));
        
        % column (regressors to control1) 
        events{i}{rIdx}{mov_len+1}.name = 'instruction';
        events{i}{rIdx}{mov_len+1}.onset = selected_instruction_onset;  % stimulus onset
        events{i}{rIdx}{mov_len+1}.duration = selected_instruction_dur; % stimulus duration
        events{i}{rIdx}{mov_len+1}.pmod = struct('name', {}, 'param', {}, 'poly', {});

        
        events{i}{rIdx}{mov_len+2}.name = 'fixation';
        events{i}{rIdx}{mov_len+2}.onset = selected_fixation_onset;  % stimulus onset
        events{i}{rIdx}{mov_len+2}.duration = selected_fixation_dur; % stimulus duration
        events{i}{rIdx}{mov_len+2}.pmod = struct('name', {}, 'param', {}, 'poly', {});

        
        events{i}{rIdx}{mov_len+3}.name = 'craving';
        events{i}{rIdx}{mov_len+3}.onset = selected_Q_craving_onset;  % stimulus onset
        events{i}{rIdx}{mov_len+3}.duration = selected_Q_craving_dur; % stimulus duration
        events{i}{rIdx}{mov_len+3}.pmod = struct('name', {}, 'param', {}, 'poly', {});

        
        events{i}{rIdx}{mov_len+4}.name = 'self';
        events{i}{rIdx}{mov_len+4}.onset = selected_Q_self_onset;  % stimulus onset
        events{i}{rIdx}{mov_len+4}.duration = selected_Q_self_dur; % stimulus duration
        events{i}{rIdx}{mov_len+4}.pmod = struct('name', {}, 'param', {}, 'poly', {});

    end
    
    %% construct events 4 - low level features
    event_files = dir(fullfile(tsv_path, ['*_ll_features.tsv']));  % all event tsv files
    num_runs = length(event_files);  % number of runs
    
    % modify this cell for each study
    for rIdx = 1:num_runs
        
        if rIdx == 1
            mov_len = 5;
            movie_list = movie_list_run1;
        end
        
        if rIdx == 2
            mov_len = 4;
            movie_list = movie_list_run2;
        end
        
        
        % each *.tsv file contains 23 columns
        
        fid = fopen(fullfile(tsv_path, event_files(rIdx).name));
        tmp_event = textscan(fid, '%f %f    %f %f %f %f %f   %s %f', 'HeaderLines', 1);
        
        % %% Read columns of use 
        movie_order = tmp_event{9};

        ll_onset = tmp_event{1};
        ll_dur = tmp_event{2};  
        selected_ll_onset = ll_onset(ismember(movie_order, movie_list));
        selected_ll_dur = ll_dur(ismember(movie_order, movie_list));
        
        
        rms = tmp_event{3};
        selected_rms = rms(ismember(movie_order, movie_list));

        spectral_centroid = tmp_event{4};  
        selected_spectral_centroid = spectral_centroid(ismember(movie_order, movie_list));

        brightness = tmp_event{5};
        selected_brightness = brightness(ismember(movie_order, movie_list));

        vibrance = tmp_event{6};  
        selected_vibrance = vibrance(ismember(movie_order, movie_list));

        total_flow = tmp_event{7};
        selected_total_flow = total_flow(ismember(movie_order, movie_list));

        
        % column (regressors to control1) 
        events{i}{rIdx}{mov_len+5}.name = 'll_features';
        events{i}{rIdx}{mov_len+5}.onset = selected_ll_onset;  % stimulus onset
        events{i}{rIdx}{mov_len+5}.duration = selected_ll_dur; % stimulus duration
        
        events{i}{rIdx}{mov_len+5}.pmod(1).name = 'rms'; % type of low level feature
        events{i}{rIdx}{mov_len+5}.pmod(1).param = selected_rms; % value of low level feature
        
        events{i}{rIdx}{mov_len+5}.pmod(2).name = 'spectral_centroid'; % type of low level feature
        events{i}{rIdx}{mov_len+5}.pmod(2).param = selected_spectral_centroid; % value of low level feature
                
        events{i}{rIdx}{mov_len+5}.pmod(3).name = 'brightness'; % type of low level feature
        events{i}{rIdx}{mov_len+5}.pmod(3).param = selected_brightness; % value of low level feature
                
        events{i}{rIdx}{mov_len+5}.pmod(4).name = 'vibrance'; % type of low level feature
        events{i}{rIdx}{mov_len+5}.pmod(4).param = selected_vibrance; % value of low level feature
                
        events{i}{rIdx}{mov_len+5}.pmod(5).name = 'total_flow'; % type of low level feature
        events{i}{rIdx}{mov_len+5}.pmod(5).param = selected_total_flow; % value of low level feature
    end
end
disp('event files are identified and loaded')

%% parallel jobs (parfor) for multiple subjects
% for i = 1:2
parfor i = 1:length(subj_list)
    % subjID = subject ID
    subjID = subj_list{i};
    
    %% run the general spm_1stLevel code w/ all input arguments!
    
    % 13 input arguments
    % root_path, glm_name, subjID, session, events, contrasts, TR, deriv, mthresh, smoothing, skip_smoothing, skip_unzip, movereg_names
%     events = events{i};
    events_subj = events{i};
    ccsl_general_spm_1stLevel(root_path, glm_name, taskname, subjID, session, events_subj, contrasts, TR, deriv, mthresh, smoothing, skip_smoothing, skip_unzip, movereg_names);
    
    disp([subjID ': 1st level analysis --> done!']);
    
end

disp('DONE!');
% system(sprintf(" slackbot -d '@minakwon' -m '%s 1st level done' ", glm_name))
