%% Alcohol DTx - movie watching project (2nd Level)
% for running 2nd level GLM analysis using ccsl_general_spm

clear all; clc; 
%% path to the github ccsl_fmri_pipeline folder 
addpath('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_spm/2ndLevel');
addpath(genpath('/usr/local/matlab_toolbox/spm12'));
addpath(genpath('/usr/local/matlab_toolbox/myFunc'));


%% details of the study 
root_path = '/data2/project_alcohol_dtx/BIDS_total'; % dont' add '/' at the end

% glm_name: spm_glm2 --> two PMs & mthresh=0.8, spm_glm2_v2 --> mthresh=0.2,
% spm_glm2_v3 --> with ccsl_general...
glm_name = 'glm_spm_ccsl_N53_b_motion';

% contrasts
% name: name of the contrast (from 1st level analysis)
% cont_img: conrast img of each contrast name (e.g., 
contrasts_2ndLevel.name = {'alc_motion', 'food_motion', 'alc_motion_vs_food_motion'};
contrasts_2ndLevel.cont_img = {'0001', '0002', '0003'}; 

% session: session (visit) number, which should be an integer (e.g., 1)
session = 1;

% covariates (file path to the covariates)
covar_file = '/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_spm/covariates/covariates_N53.tsv';
mask_path = '/data2/project_alcohol_dtx/BIDS_total/anatomical.nii';
%% subject IDs for doing 2nd level analysis

% N=10
% subj_list = {'sub-COS21001', 'sub-COS21003', 'sub-COS21004'};

% find all subject directoris (subject IDs)
path_1st_level = [root_path, '/derivatives/', glm_name, '/lev-1st'];
sujb_list_tmp = dir(fullfile(path_1st_level, 'sub-*'));   % find the file
subj_list_initial = {sujb_list_tmp.name};


% exclude_list --> subjects to be excluded
% First 4: FD mean > 0.5; based on Quality_Check_twostep.xls file in google drive
% Last 2: based on survey
exclude_list = {};


% exclude subjects in the exclude_list from subj_list
subj_list = setdiff(subj_list_initial, exclude_list);

%% for debuggin, just use first 10 subjects
%subj_list = subj_list(1:10);

%% read covariates
covars= {};

% covars = {'DSM5_score'};
% fid = fopen(covar_file);
% covar_tmp = textscan(fid, '%s %f %f %s %f %f %f %f %f', 'HeaderLines', 1);
% % 1. participant_id	 2.AUD_risk 3. gender 4. age  5.IQ  6.BDI  7.BAI  8.BIS
% fclose(fid);
% 
% % covars{1} -> covariable names (e.g., covars{1} = {'age', 'sex'}; )
% % covars{2} -> covariable values (e.g., covars{2} = [1 2; 3 4; 5 6 ; 7 8];)
% covars{1} = {'DSM5_score'};
% 
% % for loop
% for i = 1:length(subj_list)
%    tmpID = subj_list{i}; 
%    tmp_loc = strmatch(tmpID, covar_tmp{1}); % location of tmpID in covar_tmp
%    covars{2}(i, 1) = covar_tmp{3}(tmp_loc);  % DSM.5_score
% %    tmp_male = covar_tmp{3}{tmp_loc};  % 'M' or 'F'
%    
% %    if tmp_male == 'M'
% %        covars{2}(i, 2) = 1;  % male
% %    elseif tmp_male =='F'
% %        covars{2}(i,2) = 0; % female
% %    else
% %        disp('Empty cell! Please fix it and try again!');
% %    end
% end

%% run 2nd level analysis! - whole subjects

%dat_path = '/Users/wahn/nilearn_data/fMRI-language-localizer-demo-dataset/derivatives';
%root_path = '/data2/project_modelbasedMVPA/poldrack2019/derivatives/';
%  --> dat_path = fullfile(root_path, glm_name, 'lev-1st', subjID, 'ses-01');

% save_path = dat_path / glm_name / 'lev-2nd' / ses-00x

% run the 2nd level analysis code
ccsl_general_spm_2ndLevel(root_path, glm_name, subj_list, session, contrasts_2ndLevel, covars, mask_path)


system(sprintf(" slackbot -d '@minakwon' -m '%s 2nd level done' ", glm_name))

