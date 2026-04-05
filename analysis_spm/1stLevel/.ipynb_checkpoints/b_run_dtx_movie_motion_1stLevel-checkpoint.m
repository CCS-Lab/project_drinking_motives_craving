%% Yonsei two-step project (gPPI analysis)
% v1: dur as stim_dur = 1;rt_dur = 0.1;
clear all; clc  % clear workspace and console

%% version.
version = 'b_motion';

%% add path and prepare for parallel processing on server
addpath('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_spm/1stLevel')
addpath(genpath('/usr/local/matlab_toolbox/spm12'));
addpath(genpath('/usr/local/matlab_toolbox/myFunc'));

addpath(genpath('/data2/project_alcohol_dtx/BIDS_total/derivatives/fmriprep'))

%parpool(4) % use ? cores in parallel

%% extract all subjects' subject list in 'tmp_folders'
subj_list_path = '/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/subject_list/neural_subj_list_N53.csv';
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
skip_unzip = 1;  % skip unzipping
% movereg_names: column names of 6 movement regressors in the tsv file
movereg_names = {'trans_x', 'trans_y', 'trans_z', 'rot_x', 'rot_y', 'rot_z'};

% stim_dur = 1;
% rt_dur = 0.1;
% provide each glm's t-test contrast manually...
% no support for other glm yet...
contrasts{1}.name = 'alc_motion';
contrasts{1}.convec = [1/2 0 0 0 0 0  0 0 0 0 0 0   0 0 0 0 0 0   1/2 0 0 0 0 0  0 0 0 0 0 0   0 0 0 0 0 0];

contrasts{2}.name = 'food_motion';
contrasts{2}.convec = [0 1/2 0 0 0 0   0 0 0 0 0 0   0 0 0 0 0 0   0 1/2 0 0 0 0  0 0 0 0 0 0   0 0 0 0 0 0];

contrasts{3}.name = 'alc_motion_vs_food_motion';
contrasts{3}.convec = [1/2 -1/2 0 0 0 0   0 0 0 0 0 0  0 0 0 0 0 0    1/2 -1/2 0 0 0 0  0 0 0 0 0 0   0 0 0 0 0 0];

%% build 'events' for all subjects
for i = 1:length(subj_list)
    subjID = subj_list{i};
    
    %% go to the path containing each subject's *.tsv files
    % No need to change this cell for each study
    regressor_name = 'alcohol_motion';
    tsv_path = fullfile(event_path, subjID);
    
    event_files = dir(fullfile(tsv_path, ['*_alcohol_motion_filtered.tsv']));  % all event tsv files
    num_runs = length(event_files);  % number of runs
    
    %% construct events 1 - alcohol
    % modify this cell for each study
    for rIdx = 1:num_runs
        % each *.tsv file contains 23 columns
        
        fid = fopen(fullfile(tsv_path, event_files(rIdx).name));
        tmp_event = textscan(fid, '%f %f %s ', 'HeaderLines', 1);
        
        % %% Read columns of use 
        alc_onset = tmp_event{1}; %onset
        alc_dur = tmp_event{2}; % duration
        
        % column (regressor) 1,2,3
        events{i}{rIdx}{1}.name = regressor_name;
        events{i}{rIdx}{1}.onset = alc_onset;  % stimulus onset
        events{i}{rIdx}{1}.duration = alc_dur; % stimulus duration
        events{i}{rIdx}{1}.pmod = struct('name', {}, 'param', {}, 'poly', {});

    end
    
    %% construct events 2 - food     
    regressor_name = 'food_motion';
    event_files = dir(fullfile(tsv_path, ['*_food_motion_filtered.tsv']));  % all event tsv files
    num_runs = length(event_files);  % number of runs
    
    % modify this cell for each study
    for rIdx = 1:num_runs
        % each *.tsv file contains 23 columns
        
        fid = fopen(fullfile(tsv_path, event_files(rIdx).name));
        tmp_event = textscan(fid, '%f %f %s ', 'HeaderLines', 1);
        
        % %% Read columns of use 
        food_onset = tmp_event{1}; %onset
        food_dur = tmp_event{2}; % duration
        
        % column (regressor) 1,2,3
        events{i}{rIdx}{2}.name = regressor_name;
        events{i}{rIdx}{2}.onset = food_onset;  % stimulus onset
        events{i}{rIdx}{2}.duration = food_dur; % stimulus duration
        events{i}{rIdx}{2}.pmod = struct('name', {}, 'param', {}, 'poly', {});

    end
    
    %% construct events 3 - others 
    event_files = dir(fullfile(tsv_path, ['*_events_filtered.tsv']));  % all event tsv files
    num_runs = length(event_files);  % number of runs
    
    % modify this cell for each study
    for rIdx = 1:num_runs
        % each *.tsv file contains 23 columns
        
        fid = fopen(fullfile(tsv_path, event_files(rIdx).name));
        tmp_event = textscan(fid, '%s %f    %f %f %f   %f %f  %f %f   %f %f %f %f   %f %f %f %f', 'HeaderLines', 1);
        
        % %% Read columns of use 
        instruction_onset = tmp_event{3};
        instruction_dur = tmp_event{4};  
        
        fixation_onset = tmp_event{6};
        fixation_dur = tmp_event{7};  

        Q_craving_onset = tmp_event{10};
        Q_craving_dur = tmp_event{11};  

        Q_self_onset = tmp_event{14};
        Q_self_dur = tmp_event{15};  
        
        
        % column (regressors to control1) 
        events{i}{rIdx}{3}.name = 'instruction';
        events{i}{rIdx}{3}.onset = instruction_onset;  % stimulus onset
        events{i}{rIdx}{3}.duration = instruction_dur; % stimulus duration
        events{i}{rIdx}{3}.pmod = struct('name', {}, 'param', {}, 'poly', {});

        
        events{i}{rIdx}{4}.name = 'fixation';
        events{i}{rIdx}{4}.onset = fixation_onset;  % stimulus onset
        events{i}{rIdx}{4}.duration = fixation_dur; % stimulus duration
        events{i}{rIdx}{4}.pmod = struct('name', {}, 'param', {}, 'poly', {});

        
        events{i}{rIdx}{5}.name = 'craving';
        events{i}{rIdx}{5}.onset = Q_craving_onset;  % stimulus onset
        events{i}{rIdx}{5}.duration = Q_craving_dur; % stimulus duration
        events{i}{rIdx}{5}.pmod = struct('name', {}, 'param', {}, 'poly', {});

        
        events{i}{rIdx}{6}.name = 'self';
        events{i}{rIdx}{6}.onset = Q_self_onset;  % stimulus onset
        events{i}{rIdx}{6}.duration = Q_self_dur; % stimulus duration
        events{i}{rIdx}{6}.pmod = struct('name', {}, 'param', {}, 'poly', {});

    end
    
    %% construct events 4 - low level features
    event_files = dir(fullfile(tsv_path, ['*_ll_features_filtered.tsv']));  % all event tsv files
    num_runs = length(event_files);  % number of runs
    
    % modify this cell for each study
    for rIdx = 1:num_runs
        % each *.tsv file contains 23 columns
        
        fid = fopen(fullfile(tsv_path, event_files(rIdx).name));
        tmp_event = textscan(fid, '%f %f    %f %f %f %f %f  %s %f', 'HeaderLines', 1);
        
        % %% Read columns of use 
        ll_onset = tmp_event{1};
        ll_dur = tmp_event{2};  
        
        rms = tmp_event{3};
        spectral_centroid = tmp_event{4};  
        brightness = tmp_event{5};
        vibrance = tmp_event{6};  
        total_flow = tmp_event{7};
        
        % column (regressors to control1) 
        events{i}{rIdx}{7}.name = 'll_features';
        events{i}{rIdx}{7}.onset = ll_onset;  % stimulus onset
        events{i}{rIdx}{7}.duration = ll_dur; % stimulus duration
        
        events{i}{rIdx}{7}.pmod(1).name = 'rms'; % type of low level feature
        events{i}{rIdx}{7}.pmod(1).param = rms; % value of low level feature
        
        events{i}{rIdx}{7}.pmod(2).name = 'spectral_centroid'; % type of low level feature
        events{i}{rIdx}{7}.pmod(2).param = spectral_centroid; % value of low level feature
                
        events{i}{rIdx}{7}.pmod(3).name = 'brightness'; % type of low level feature
        events{i}{rIdx}{7}.pmod(3).param = brightness; % value of low level feature
                
        events{i}{rIdx}{7}.pmod(4).name = 'vibrance'; % type of low level feature
        events{i}{rIdx}{7}.pmod(4).param = vibrance; % value of low level feature
                
        events{i}{rIdx}{7}.pmod(5).name = 'total_flow'; % type of low level feature
        events{i}{rIdx}{7}.pmod(5).param = total_flow; % value of low level feature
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
