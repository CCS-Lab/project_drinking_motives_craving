# project_alcohol_dtx - Movie_watching [SPM analysis]
* Codes to run glm analysis using spm

-------

## 0. Create events tsv file 
* Before running the 1st level codes, run `chmod -R 777 /data2/project_alcohol_dtx/BIDS_total/derivatives/fmriprep/` so that linux has permission to read the files!
* __`a_create_event_regressors.ipynb`__
    * create event tsv files of continuous regressors (alcohol motion & food motion)
    * output
        * `/data2/project_alcohol_dtx/movie_watching_preprocess/{subjID}/movie_fMRI_sub-{subjID}_run{RUN}_events_timematched_food_motion.tsv`
        * `/data2/project_alcohol_dtx/movie_watching_preprocess/{subjID}/movie_fMRI_sub-{subjID}_run{RUN}_events_timematched_alcohol_motion.tsv`
        
* __`b_create_event_tsv_other_events.ipynb`__
    * create event tsv files of events (fixation, instruction, question etc)
    * output
        * `/data2/project_alcohol_dtx/movie_watching_preprocess/{subjID}/movie_fMRI_{subjID}_run-{RUN}_events.tsv`
 
* __`c_create_event_tsv_low_level_features.ipynb`__
    * create event tsv files of 5 low-level features
    * output 1: without filtering sleep & motion outliers
        * `/data2/project_alcohol_dtx/movie_watching_preprocess/{subjID}/movie_fMRI_{subjID}_run-{RUN}_ll_features.tsv`
    * output 2: filtering sleep & motion outliers
        * `/data2/project_alcohol_dtx/movie_watching_preprocess/{subjID}/movie_fMRI_{subjID}_run-{RUN}_ll_features_filtered.tsv`
        
* __`d_create_cov.ipynb`__
    * create covariates csv file for 2nd level GLM 
    * output
        * `../covariates/covarites_N58.csv`

* __`get_reversed_subjlist.ipynb`__
    * create subject list of original movie watching orders & reversed movie watching orders
    * output
        * `../../analyis_mri/subject_list/neural_subj_list_NOTreversed_N32.csv`
        * `../../analyis_mri/subject_list/neural_subj_list_reversed_N26.csv`

  
## GLM 
* __a. alcohol motion (each movie)__
    * GLM output: `glm_spm_ccsl_N58_a_alc_motion_each_movie`
    * 1st level code: `a_run_dtx_each_movie_alc_motion_1stLevel.m`
    * 2nd level code: X
    * Main regressor: alcohol with motion (for each movie)
    * Contrast: 15 contrasts, one for each movie
        * `movie_order_1`,  `movie_order_2`, `movie_order_3`, ..., `movie_order_14`, `movie_order_15`
    * Covariates:
        * 4 events: instruction, fixation, craving response, self-relatedness response  
        * 5 low-level visual and auditory features: rms, spectral_centroid, brightness, vibrance, total_flow
        * 6 motion regressors

* __a. food motion (each movie)__
    * cf. food motion has 2 files
    * GLM output: `glm_spm_ccsl_N32_a_food_motion_each_movie`
        * original movie order (N = 32)
        * 1st level code: `a_run_dtx_each_movie_food_motion_1stLevel.m`
    * GLM output: `glm_spm_ccsl_N26_a_food_motion_each_movie`
        * reversed movie order (N = 26) 
        * 1st level code: `a_run_dtx_each_movie_food_motion_1stLevel_rev.m`
    * Main regressor: food with motion (for each movie)
    * Contrast: 15 contrasts, one for each movie
        * `movie_order_1`,  `movie_order_2`, `movie_order_3`, ..., `movie_order_14`, `movie_order_15`
    * Covariates:
        * 4 events: instruction, fixation, craving response, self-relatedness response  
        * 5 low-level visual and auditory features: rms, spectral_centroid, brightness, vibrance, total_flow
        * 6 motion regressors

* __b. movie-motion__
    * GLM output: `glm_spm_ccsl_N58_b_motion`
    * 1st level code: `b_run_dtx_movie_motion_1stLevel.m`
    * 2nd level code: `b_movie_motion_run_2ndLevel_N58_cov1.m`
        * covariate: `DSM.5_score` 
    * Main regressor: alcohol with motion, food with motion (across all movies)
    * Contrast: 3 contrasts
        * `alc_motion`
        * `food_motion`
        * `alc_motion_vs_food_motion`
    * Covariates:
        * 4 events: instruction, fixation, craving response, self-relatedness response  
        * 5 low-level visual and auditory features: rms, spectral_centroid, brightness, vibrance, total_flow
        * 6 motion regressors

* __c. blocks__
    * GLM output: `glm_spm_ccsl_N58_c_blocks`
    * 1st level code: `c_run_dtx_blocks_1stLevel.m`
    * 2nd level code: `c_run_dtx_movie_c_blocks_2ndLevel_DSM.m`
        * covariate: X
        * two-sample t-test: sample divided based on DSM5
            * low-risk: non, mild AUD (< 4)
            * high-risk moderate, severe AUD (>= 4)
    * Main regressor: movie, craving, self
    * Contrast: 4 contrasts
        * `movie_order_1`,  `movie_order_2`, `movie_order_3`, ..., `movie_order_14`, `movie_order_15`
    * Covariates:
        * 4 events: instruction, fixation
        * 5 low-level visual and auditory features: rms, spectral_centroid, brightness, vibrance, total_flow
        * 6 motion regressors

* __d. movies__
    * GLM output: `glm_spm_ccsl_N58_d_movies`
    * 1st level code: `d_run_dtx_movie_1stLevel.m`
    * 2nd level code: X
    * Main regressor: movie
    * Contrast: 15 contrasts
        * `movie`
        * `craving`
        * `self_ref`
        * `craving_vs_self`
    * Covariates:
        * 4 events: instruction, fixation, craving response, self-relatedness response  
        * 5 low-level visual and auditory features: rms, spectral_centroid, brightness, vibrance, total_flow
        * 6 motion regressors


## Beta extraction 
* 1_extract_roi_mask_NCS.m
    * Use this code if you don't have roi files
    * I already extracted 24 roi spheres based on NCS Kober, so skipped this one! 
* 2_run_extract_roi_mean_a_alc_motion.
