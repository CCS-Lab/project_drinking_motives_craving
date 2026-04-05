function [] = ccsl_general_spm_2ndLevel(root_path, glm_name, subj_list, session, contrasts_2ndLevel, covars, mask_path)
% Matlab code for running 2nd-level analysis (BIDS data), multiple
% sessions, for any task/study...!
% only for one-step t-tests though...

% set defaults
if ~exist('root_path','var'), error('root_path is missing!'); end
if ~exist('glm_name','var'), error('glm_name is missing!'); end
if ~exist('subj_list','var'), error('subj_list is missing!'); end
if ~exist('session','var'), error('session number is missing!'); end
if ~exist('contrasts_2ndLevel','var'), error('contrasts_2ndLevel is missing!'); end
if ~exist('covars','var'), error('covars (covariate file) is missing!'); end


if (length(covars)==0)
    output_path = fullfile(root_path, 'derivatives', glm_name, 'lev-2nd', ['ses-' num2str(session,'%02.f')]);
else
    cov_num = size(covars{1},2);
    output_path = fullfile(root_path, 'derivatives', glm_name, ['lev-2nd_cov', num2str(cov_num)], ['ses-' num2str(session,'%02.f')]);
end

%subjIDs_name = {'sub-01', 'sub-02'};
numSubjs = length(subj_list);  % number of subjects

%% Initialise SPM defaults
spm('Defaults','fMRI');
spm_jobman('initcfg');

%%
for i = 1:length(contrasts_2ndLevel.name)
    
    %cond = contrast_list{i};
    contrast_name = contrasts_2ndLevel.name{i};  % name of the condition
    contrast_num = contrasts_2ndLevel.cont_img{i}; % condition number
    
    %% specification
    matlabbatch = [];
    output_dir = fullfile(output_path, [contrast_name '_N' num2str(numSubjs)]);
    mkdir( output_dir )
    %scanFiles = strcat(root_path, 'fmriprep/', subj_list' ,'/ ', ['ses-' num2str(session,'%02.f')] , '/func', '/con_', contrast_num, '.nii,1' );  % if using subjIDs_name
    scanFiles = strcat(root_path, '/derivatives/', glm_name, '/lev-1st/ ', subj_list' ,'/ ', ['ses-' num2str(session,'%02.f')] , '/con_', contrast_num, '.nii,1' );  % if using subjIDs_name
    
    matlabbatch{1}.spm.stats.factorial_design.dir = { output_dir };
    matlabbatch{1}.spm.stats.factorial_design.des.t1.scans = scanFiles;
    %matlabbatch{1}.spm.stats.factorial_design.cov = struct('c', {}, 'cname', {}, 'iCFI', {}, 'iCC', {});
    
    if (length(covars)==0)
        matlabbatch{1}.spm.stats.factorial_design.cov = struct('c', {}, 'cname', {}, 'iCFI', {}, 'iCC', {});
    else
        for cIdx = 1:cov_num
            matlabbatch{1}.spm.stats.factorial_design.des.mreg.mcov(cIdx).c = covars{2}(:, cIdx);
            matlabbatch{1}.spm.stats.factorial_design.des.mreg.mcov(cIdx).cname = covars{1}{cIdx};
%             matlabbatch{1}.spm.stats.factorial_design.cov(cIdx).iCFI = 1;
            matlabbatch{1}.spm.stats.factorial_design.des.mreg.mcov(cIdx).iCC = 1;
            matlabbatch{1}.spm.stats.factorial_design.des.mreg.incint = 1;
        end
    end
    
    matlabbatch{1}.spm.stats.factorial_design.multi_cov = struct('files', {}, 'iCFI', {}, 'iCC', {});
    matlabbatch{1}.spm.stats.factorial_design.masking.tm.tm_none = 1;
    matlabbatch{1}.spm.stats.factorial_design.masking.im = 0;
    matlabbatch{1}.spm.stats.factorial_design.masking.em = {mask_path};
    matlabbatch{1}.spm.stats.factorial_design.globalc.g_omit = 1;
    matlabbatch{1}.spm.stats.factorial_design.globalm.gmsca.gmsca_no = 1;
    matlabbatch{1}.spm.stats.factorial_design.globalm.glonorm = 1;
    
    if exist(fullfile(output_dir, 'SPM.mat'))
        fprintf('\n SPM.mat exists in this directory. Overwriting SPM.mat file! \n\n')
        delete(fullfile(output_dir, 'SPM.mat'))
    end
    
    spm_jobman('run', matlabbatch)
    disp(['2nd Level ' contrast_name ' model is specified']);
    
    %% estimation
    matlabbatch = [];
    matlabbatch{1}.spm.stats.fmri_est.spmmat = { fullfile(output_dir, 'SPM.mat') };
    matlabbatch{1}.spm.stats.fmri_est.method.Classical = 1;
    spm_jobman('run', matlabbatch)
    
    %% T-contrast (one-step t-test)
    matlabbatch = [];
    matlabbatch{1}.spm.stats.con.spmmat = { fullfile(output_dir, 'SPM.mat') };
    matlabbatch{1}.spm.stats.con.consess{1}.tcon.name = [contrast_name '_N' num2str(numSubjs)];
    matlabbatch{1}.spm.stats.con.consess{1}.tcon.convec = 1;
    matlabbatch{1}.spm.stats.con.consess{1}.tcon.sessrep = 'none';
    matlabbatch{1}.spm.stats.con.delete = 1;
    spm_jobman('run', matlabbatch)
    
    disp( [[contrast_name '_N' num2str(numSubjs)] ' contrast is created'])
    disp( ['All done: ' glm_name ', ' contrast_name] )
    
end

end
% end of code

