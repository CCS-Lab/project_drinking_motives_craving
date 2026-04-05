# project_alcohol_dtx - Movie_watching 

## 0_behav_data_process[https://github.com/CCS-Lab/project_alcohol_dtx/tree/main/Movie_watching/analysis_mri/0_behav_data_preprocess]
### 0) Data 
* visit 2 (SNU) survey: Download data as numeric, csv from qualtrics 
* visit 1 (Samsung Medical Center) survey: Checkout the codes `0_survey_coding_visit1.ipynb` to download data from google drive
* movie-watching task data: github repo `~/github_repo/project_alcohol_dtx/Movie_watching/data/fMRI/`

### 1) Process survey data 
* `0_survey_coding_fMRI.ipynb`: Process visit2 (SNU) survey data 
    * Output: `./processed_data/MOV_fMRI_survey_results_n54.csv`

* `0_survey_coding_visit1_handcoding.ipynb`: Process visit1 survey data 
    * '참가자 데이터' provided summary scores, but some differs from my hand-coded summary scores
    * N15 used the provided summary scores, but from N34 I used the hand-coded scores except for PSQI (Planning to use hand-coded scores for PSQI in the future)
    * from N43, 참가자 데이터 changed a bit. No longer using the summary score, and accordingly not using PSQI for now.
    * from N58, we do have PSQI score, but not adding it. Not super relevant to this study! 
    * Output: `./processed_data/VISIT1_survey_results_n00.csv`

### 2) Process movie-watching task data
* `1_DTx_movie_task_data_processing.R`: Process movie watching task data
    * Output:
        * './processed_data/MOV_fMRI_movie_data_n00.csv'
        * './processed_data/MOV_fMRI_movie_data_n00.RData'

### 3) Concat task and survey data
* `2_DTx_movie_all_behav_data.R`: Concat task and survey data 
    * Output dir: './processed_data/' 
        * `df_all_N00.csv`: dataframe with movie task + visit1 survey + visit2 survey 
        * `df_concat_survey_N00.csv`: dataframe with survey
        
### 4) Play with behavioral data 
* `3_DTx_movie_check_behav_data.R`
    * Check behavioral data's distribution 
    * Check correlation between variables
    * Allocate alc_group, although I'm not using it anymore (Check group difference in measures)
    
* `4_PCA.Rmd`
    * Run PCA_all and update df_all 
    * Check correlation across different PCAs
    * Output:
        * figures: './figures_n00'
        * updated df_all: `./processed_data/df_concat_survey_pca_N00.csv`
     
* `5_PCA_and_corr.R`
    * Check correlation between PCA_all and other measures
    * correlation plot & scatterplot
    * figures: `./figures_n00`
       
### Outdated
* `etc_DTx_movie_check_group_identify.R`: codes to check group identities based on various criteria
    * Check previous codes for this. Deleted for N51 sample
 
  
-----------------------------------------------------------------
## 1_fMRI_data_preprocess[https://github.com/CCS-Lab/project_alcohol_dtx/tree/main/Movie_watching/analysis_mri/1_fMRI_data_preprocess]
### 0) Data 
* fmriprep output: `/data2/project_alcohol_dtx/BIDS/BIDS_*/fmriprep/`
* go to `fmri_preprocessing_mina`[https://github.com/CCS-Lab/project_alcohol_dtx/tree/main/fmri_preprocessing_mina] to check the codes 

### 1) Process after-fmriprep
* `1_preprocess_afterfmriprep_*.ipynb`: Regress out all nuisance regressors from the fmriprep output 
    * Create corresponding files for each BIDS_* by copy/pasting one of the previous files
    * Run the codes! 

### 2) Check data 
* `2_check_headmotion.ipynb`: Check head motion & Save time-matched events tsv files 
    * 1) Check time-series of FD before censoring 
    * 2) Check Percentage of censored TR - Total scans & Movie scans
    * 3) Check head motion of each movie - Before & after censoring
    * 4) Check outliers after censoring
    * 5) Check number of scans of each movie per participant => No need to do it, as we are using exact interpolation, but just to check! 
    
### Others) 
* `etc_2_before_after_censoring.ipynb`: Visually check time-series before and after censoring
    * Need to run 


-----------------------------------------------------------------
## 2_video_feature_extract[https://github.com/CCS-Lab/project_alcohol_dtx/tree/main/Movie_watching/analysis_mri/2_video_feature_extract]
### 0) Data 
* `0_check_video.ipynb`
* `1_0_extract_low_level_features.ipynb`: extract low-level visual and auditory features using pliers
* `1_1_check_low_level_features.ipynb`: check the extracted low-level visual and auditory features
* `2_extract_continuous_regressors.ipynb`: From continuous ratings of the video, create dataframe
    * data: 'project_alcohol_dtx/Movie_Watching/continuous_measure_alcohol/data/'
    * output: 

-----------------------------------------------------------------
## 3_voice_data_preprocess[https://github.com/CCS-Lab/project_alcohol_dtx/tree/main/Movie_watching/analysis_mri/3_voice_data_preprocess]
### 0) Data 
* `0_extract_word_embeddings_v4_q2.ipynb`: 
* `1_check_with_pca.ipynb`: 
 
-----------------------------------------------------------------
## Hypotheses testing - 
* a) Shen 268 atlas
* b) Shen 11 network 
* c) weightmap - Neurobiological Craving Signature (NCS)

### 0) Prepare data - Check brain mask & Extract data 
* `00_get_subject_list.ipynb`: Save subject list & Filter df_all (which came from `0_behav_data_preprocess`
    * Behavioral subject list: N = 61
    * Neural subjet list: N = 58
* `a_0_check_brainmask_Shen.ipynb`: No need to run again, if you once ran it for previous samples 
* `a_1_create_data_Shen_interpolate.ipynb`: Extract time-series data for each ROI 
* `a_2_concat_data_Shen.ipynb`: Concat subjects' data into single file per ROI
 
### 1) Behavioral data
* `0_behav_analysis.R`
    * Check correlation between PC1_all & mean_craving
    * Run linear mixed effects model (+ Plot the relevant plot)
    * figures: `figures_behav_n58`

### 2) fMRI data - ISC 
* `3_0_0_looISC_Shen.ipynb`: 
* `3_0_1_looISC_plot_Shen.ipynb`: 

### 3) fMRI data - ISRSA 
* `a_4_0_ISRSA_create_sim_mat.ipynb`: Create similarity matrices and save as pickle
* `a_4_1_ISRSA.ipynb`: Check if py files below are working
* `a_4_1_0_ISRSA_craving_corr_Shen.py`: Codes to run ISRSA with `craving` behavioral similarity matrix computed as `correlation`
* `a_4_1_1_ISRSA_craving_dist_Shen.py`: Codes to run ISRSA with `craving` behavioral similarity matrix computed as `distance`
* `a_4_1_2_ISRSA_self_corr_Shen.py`: Codes to run ISRSA with `self-relatedness` behavioral similarity matrix computed as `correlation`
* `a_4_1_run_ISRSA_Shen.sh`: Shell file to run 10 different py files at once in 2 tmux sessions
* `a_4_2_ISRSA_plot_Shen.ipynb`: Check ISRSA results

### Others) 
* `etc_pairwiseISC_Shen_nltools.ipynb`: PairwiseISC using nltools 
* `etc_pairwiseISC_Shen.ipynb`: Hand-coded PairwiseISC 
* `etc_replicate_ISRSA_from_scratch.ipynb`: Replicate nltools results using hand-codes from scratch
* `etc_correlation_between_behav_matrix.ipynb`: Check correlation between behavioral similarity matrix (IS-RSA)

_Mina Kwon, 2024 Feb_