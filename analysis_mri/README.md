# project_drinking_motive_craving/analyis_mri

## 0_behav_data_process[https://github.com/CCS-Lab/project_drinking_motive_craving/tree/main/Movie_watching/analysis_mri/0_behav_data_preprocess]

### 1) Process survey data 
* `0_survey_coding_fMRI.ipynb`: Process visit2 survey data 

* `0_survey_coding_visit1_handcoding.ipynb`: Process visit1 survey data 
    * Data provided summary scores, but some differs from my hand-coded summary scores

### 2) Process movie-watching task data
* `1_DTx_movie_task_data_processing.R`: Process movie watching self-report ratings

### 3) Concat task and survey data
* `2_DTx_movie_all_behav_data.R`: Concat task and survey data 

### 4) Play with behavioral data 
* `3_DTx_movie_check_behav_data.R`
    * Check behavioral data's distribution 
    * Check correlation between variables
    * Allocate alc_group, although I'm not using it anymore (Check group difference in measures)
    
* `4_PCA.Rmd`
    * Run PCA_all and update df_all 
    * Check correlation across different PCAs
     
* `5_PCA_and_corr.R`
    * Check correlation between PCA_all and other measures
    * correlation plot & scatterplot
  
-----------------------------------------------------------------
## 1_fMRI_data_preprocess[https://github.com/CCS-Lab/project_drinking_motive_craving/tree/main/Movie_watching/analysis_mri/1_fMRI_data_preprocess]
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


-----------------------------------------------------------------
## 2_video_feature_extract[https://github.com/CCS-Lab/project_alcohol_dtx/tree/main/Movie_watching/analysis_mri/2_video_feature_extract]
### 0) Data 
* `0_check_video.ipynb`
* `1_0_extract_low_level_features.ipynb`: extract low-level visual and auditory features using pliers
* `1_1_check_low_level_features.ipynb`: check the extracted low-level visual and auditory features
* `2_extract_continuous_regressors.ipynb`: From continuous ratings of the video, create dataframe

-----------------------------------------------------------------
## 3_voice_data_preprocess[https://github.com/CCS-Lab/project_alcohol_dtx/tree/main/Movie_watching/analysis_mri/3_voice_data_preprocess]
### 0) Data 
* `0_extract_word_embeddings_1_Tokenization.ipynb`: Tokenize text data 
* `0_extract_word_embeddings_2_create_vectors.ipynb`: Create speech embedding vectors
* `0_extract_word_embeddings_3_create_vectors_wo_Tokenize.ipynb`: Create speech embedding vectors without tokenization 
* `1_compare_similarities-N53.ipynb`: Model comparison to choose the best model (behavioral sample N = 53)
* `1_compare_similarities-N61.ipynb`: Model comparison to choose the best model (fMRI sample N = 61)

-----------------------------------------------------------------
## Hypotheses testing
* a) Shen 268 atlas
* c) weightmap - Neurobiological Craving Signature (NCS)

### 0) Prepare data - Check brain mask & Extract data (a only)
* `a_0_check_brainmask_Shen.ipynb`: Check brain mask (shen 268 atlas)
* `a_1_create_data_Shen_interpolate.ipynb`: Extract time-series data for each ROI 
* `a_2_concat_data_Shen.ipynb`: Concat subjects' data into single file per ROI
 
### 1) Behavioral anlayis (Fig. 1)
* `0_behav_analysis.R`
    * Check correlation between alcohol use severity, mean_craving, self-relatedness
    * Run linear mixed effects model (+ Plot the relevant plot)

### 2) fMRI data - ISC
* `a_3_0_0_looISC_Shen.ipynb`: run leave-one-out Intersubject correlation using Shen atlas
* `a_3_0_1_looISC_plot_Shen.ipynb`: plot ISC results

### 3) fMRI data - ISRSA (Fig. 2)
* `[a/c]_4_0_ISRSA_create_sim_mat.ipynb`: Create similarity matrices and save as pickle
* `[a/c]_4_1_ISRSA.ipynb`: Check if py files below are working
* `[a/c]_4_1_0_ISRSA_craving_corr_Shen.py`: Codes to run ISRSA with `craving` behavioral similarity matrix computed as `correlation`
* `[a/c]_4_1_1_ISRSA_craving_dist_Shen.py`: Codes to run ISRSA with `craving` behavioral similarity matrix computed as `distance`
* `[a/c]_4_1_2_ISRSA_self_corr_Shen.py`: Codes to run ISRSA with `self-relatedness` behavioral similarity matrix computed as `correlation`
* `[a/c]_4_1_run_ISRSA_Shen.sh`: Shell file to run 10 different py files at once in 2 tmux sessions
* `[a/c]_4_2_ISRSA_plot_Shen.ipynb`: Check ISRSA results

### 4) Regression analysis (Table S1, S2, S3)
* `c_5_0_#_ISRSA_regression_BEHAV1_BEHAV2_NCS.ipynb`: Regression analysis using similarity matrices, explaning NCS synchrony 
* `c_5_0_run_ISRSA_regression_NCS.sh`: Run regression analysis
* `c_5_1_ISRSA_regression_check_results_NCS.ipynb`: Check results 

### 5) Dynamic ISC (Fig 3C, Fig. 3D)
* `c_6_0_create_data_dynamic_NCS.ipynb`: Applies sliding window (WS) and lag (LAG) parameters to segment raw time-series into overlapping windoww
* `c_6_1_dynamic_ISC_NCS.py`: Computes Pearson correlations between every possible subject pair for each time window
* `c_6_2_dynamic_ISC_validate_NCS.ipynb`: validate NCS, that it is more responsive to alcohol cues than food cues 

### 6) Regression using Dynamic ISC (Fig. 4)
* `c_7_0_dynamic_ISC_regression_NCS.ipynb`: Run regression model using the dynamic ISC time-series
* `c_7_1_0_check_dynamic_ISC_regression_motions_NCS.ipynb`: Generates main figures showing the correlation between dynamic ISC and cue presence (alcohol/food)
* `c_7_2_check_dynamic_ISC_regression_motions_NCS_beta.ipynb`: Check beta values (Fig. 4D)

### Others) 
* `etc_pairwiseISC_Shen_nltools.ipynb`: PairwiseISC using nltools 
* `etc_pairwiseISC_Shen.ipynb`: Hand-coded PairwiseISC 
* `etc_replicate_ISRSA_from_scratch.ipynb`: Replicate nltools results using hand-codes from scratch
* `etc_correlation_between_behav_matrix.ipynb`: Check correlation between behavioral similarity matrix (IS-RSA)

-----------------------------------------------------------------
## rule_out_other_masks
* Repeating the same set of NCS analyses using BRS, PINES, NPS neural masks

_Mina Kwon, 2026 April_