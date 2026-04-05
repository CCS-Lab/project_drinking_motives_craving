clear all; clc;
%% Define input arguments
workdir = '/home/minakwon/github_repo/project_alcohol_dtx/analysis_spm/beta_extraction';
root_path = '/data2/project_alcohol_dtx';
addpath(genpath(workdir));
addpath(genpath('/usr/local/matlab_toolbox/spm12'));

% GLM information 
glm_name = 'glm_spm_ccsl_N53_b_motion';
sphere_radius = '3mm';
sessions = {'ses-01'}; % session folder under the first level result folder (NEED TO CHECK THIS) 

% path 
firstlevelDir = fullfile(root_path, 'BIDS_total/derivatives/', glm_name, 'lev-1st');


%%%%%%%%%%%%%%%%%%%%%%%% CHANGE %%%%%%%%%%%%%%%%%%%%%%%%
% extracted from spm fmri 
% roiDir = fullfile(root_path, ['movie_watching_brain_mask/from_glm/' glm_name '_' sphere_radius '_spm_based']); % path where ROI atlas files are saved
% saveDir = fullfile(firstlevelDir, 'beta_extracted_spm_based'); % path to save the extracted beta files (new folder will be created) 

% extracted from xjview, manually 
roiDir = fullfile(root_path, ['movie_watching_brain_mask/from_glm/' glm_name '_' sphere_radius '_manual']); % path where ROI atlas files are saved 
saveDir = fullfile(firstlevelDir, 'beta_extracted_manual'); % path to save the extracted beta files (new folder will be created) 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%



% Get subject List 
subjectList = dir(fullfile(firstlevelDir, 'sub*'));
subjectList = {subjectList(:).name}';

%%  contrast 1
contrasts = {'con_0001.nii', 'con_0002.nii', 'con_0003.nii'}; % contrast of the first level you want to extract (need to be the exact file name of the first level contrast) 
roiList = dir(fullfile(roiDir, 'b_motion_alc_vs_food_*.nii'));
roiList = roiList(~endsWith({roiList.name},'_.nii'));
roifiles = {roiList(:).name}';

%RUN FUNCTION 
extract_roi_mean(firstlevelDir, subjectList, saveDir, roiDir, roifiles, contrasts, sessions) 


