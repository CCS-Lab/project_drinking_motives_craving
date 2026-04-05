function[] = extract_roi_mean(firstlevelDir, subjectList, saveDir, roiDir, roifiles, contrasts, sessions) 
%% input variables
% firstlevelDir = '/data2/project_modelbasedMVPA/poldrack2019/derivatives/fmriprep/spm_glm1/lev-1st';
% saveDir = '/home/kmario4180/workspace/fMRI_pipeline/extract_beta_values/poldrack2019/derivatives/spm_glm1';
% roiDir = '/home/kmario4180/workspace/fMRI_pipeline/extract_beta_values/ROI_atlas';

% contrasts = {'con_0001.nii'};
% sessions = {'ses-01'};

%% 0. prepare environments 
addpath(genpath('/usr/local/matlab_toolbox/spm12'));

% create save directory if it not exist
% save_path = fullfile(saveDir, 'extracted_beta');
save_path = saveDir;
if not(isfolder(save_path))
    mkdir(save_path)
end

%% get ROI list
% roiList = dir(fullfile(roiDir, '*.nii'));
% roiList = roiList(~endsWith({roiList.name},'_.nii'));
% roifiles = {roiList(:).name}';
roinames = cellfun(@(x) strrep(x,'.nii',''),roifiles,'UniformOutput',false);
numROIs = length(roifiles);

%% 1. subject list
numSubj = length(subjectList);

%% 2. extract mean beta value from each first level image file 
for con = 1:length(contrasts)
    disp(contrasts{con});
    disp('being processed');
    beta_files = fullfile(firstlevelDir, subjectList(:,1)', sessions{1}, contrasts{con});
    beta_extracted = nan(numSubj, length(roinames));
    
    for s = 1:length(beta_files)
        disp(beta_files{s});
        beta_file = beta_files{s};
        for r = 1:numROIs
            roiPath = fullfile(roiDir, roifiles{r});
            beta_extracted(s,r) = getBeta_singleSubj(beta_file, roiPath); % extract beta values using 'getBeta_singleSubj function'
            
            % clean ROI files 1) remove changed files 2) rename *_original.nii
            delete(roiPath);
            movefile(strrep(roiPath, '.nii', '_original.nii'), roiPath);
        end 
    end
    
    result = array2table(beta_extracted, 'RowNames', subjectList, 'VariableNames', roinames); 
    % save as csv file 
    savename = fullfile(save_path, ['beta_', strrep(contrasts{con}, '.nii', ''), '-N',num2str(numSubj),'.csv']);
%     savename = fullfile(save_path, ['beta_con', num2str(con), '-N',num2str(numSubj),'.csv']);
    writetable(result, savename, 'Delimiter', ',', 'QuoteStrings', true, 'WriteRowNames', true);
    disp([' - saved in ', savename]);
    
    
   
end

