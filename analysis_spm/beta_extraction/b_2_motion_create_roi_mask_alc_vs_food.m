% sphre ROI extraction (3mm) based on 2nd Level results 

clear all; clc; 
%% path to the github ccsl_fmri_pipeline folder 
workdir = '/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_spm/beta_extraction';
addpath(genpath(workdir));

savedir = '/data2/project_alcohol_dtx/movie_watching_brain_mask/from_glm';
if ~exist(savedir)
    mkdir(savedir);
end
%% Use MarsBaR to make spherical ROIs
%% Set general options
glm_name = 'glm_spm_ccsl_N53_b_motion';
short_name = 'b_motion_alc_vs_food'; % This would be the suffix of the output files and also used in outDir name

sphereRadius = 3; % mm


%%%%%%%%%%%%%%%%%%%%%% CHANGE %%%%%%%%%%%%%%%%%%%%%%
outDir = [savedir, '/', glm_name, '_', num2str(sphereRadius), 'mm', '_manual'];
file_path = [workdir, '/glm_peak_voxels','/b_motion_alc_motion_vs_food_motion_peak_voxels_manual_N53.txt'];

% outDir = [savedir, '/', glm_name, '_', num2str(sphereRadius), 'mm', '_spm_based'];
% file_path = [workdir, '/glm_peak_voxels','/b_motion_alc_motion_vs_food_motion_peak_voxels_spm_based_N53.txt'];
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


if ~isdir(outDir)
    mkdir(outDir);
end

% coordinates are nvoxels rows by 3 columns for X,Y,Z

% (alternatively, or better, you could put these in a text file and read
% them in using the dlmread function)

T = readtable(file_path);

% %% Regressor - popularity (stimulus onset & duration)
coords = T{:,2:4};
labels = T{:,1};

%% Error checking: directory exists, MarsBaR is in path

if ~exist('marsbar')
    error('MarsBaR is not installed or not in your matlab path.');
end

marsbar

%% Make rois
fprintf('\n');

for i=1:size(coords,1)
    thisCoord = coords(i,:);

    fprintf('Working on ROI %d/%d...', i, size(coords,1));

%     roiLabel = sprintf('%s_%i_%i_%i', labels{i},thisCoord(1), thisCoord(2), thisCoord(3)); % Removing the infor of coordinate. spm12 is not reading those with '-'.... 

   roiLabel = sprintf('%s', labels{i}); % Removing the infor of coordinate. spm12 is not reading those with '-'.... 
   sphereROI = maroi_sphere(struct('centre', thisCoord, 'radius', sphereRadius));

   outName = fullfile(outDir, sprintf('%s_%dmm_%s_roi', short_name, sphereRadius, roiLabel));

   % save MarsBaR ROI (.mat) file
   saveroi(sphereROI, [outName '.mat']);

   % save the Nifti (.nii) file
   save_as_image(sphereROI, [outName '.nii']);

   fprintf('done.\n');

end


fprintf('\nAll done. %d ROIs written to %s.')

% %% save as a single nii file
% addpath(genpath('nifti_tools')); % git clone https://github.com/sergivalverde/nifti_tools.git
% fileNames = dir([outDir, '/*.nii']);
% fileNames = {fileNames.name};
% for k = 1:numel(fileNames)
%     fname = fullfile(outDir, fileNames{k});
%     z(k) = load_nii(fname);
% %     y(:,:,:,k) = z(k).img;
%     tmp = z(k).img;
%     tmp(tmp == 1) = k;
%     y_single(:,:,:,1) = tmp;
%     
%     
% end
% 
% % create the ND Nifti file
% output = make_nii(y);
% 
% 
% % save it to a file
% save_path = fullfile(outDir, sprintf('%s_%dmmsphere_all_%i_rois.nii', version, sphereRadius, length(fileNames)));
% 
% save_nii(output, save_path);

