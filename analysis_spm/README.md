# project_alcohol_dtx - Movie_watching [SPM analysis]
* Codes to run glm analysis using spm

-------

## 0. Create events tsv file 
* Before running the 1st level codes, run `chmod -R 777 /data2/project_alcohol_dtx/BIDS_total/derivatives/fmriprep/` so that linux has permission to read the files!
* __`a_create_event_regressors.ipynb`__
    * create event tsv files of continuous regressors (alcohol motion & food motion)
        
* __`b_create_event_tsv_other_events.ipynb`__
    * create event tsv files of events (fixation, instruction, question etc)
 
* __`c_create_event_tsv_low_level_features.ipynb`__
    * create event tsv files of 5 low-level features
        
* __`d_create_cov.ipynb`__
    * create covariates csv file for 2nd level GLM 

  
## GLM 
### 1stLevel
* `run_alc_food_motion_1stLevel.m`: Models neural responses to alcohol vs. food cues while controlling for motion and low-level sensory features
    * Primary Regressors: Alcohol or Food onset/duration within each vidoe
    * Covariates:
        * 4 task covariates: instruction, fixation, craving response, self-relatedness response  
        * 5 low-level visual and auditory features: rms, spectral_centroid, brightness, vibrance, total_flow
        * 6 motion regressors from fMRIPrep
    * Contrast: 3 contrasts
        * `alc_motion`
        * `food_motion`
        * `alc_motion_vs_food_motion`
* `ccsl_general_spm_1stLevel.m`: In-house function running GLM 1st level 

### 2ndLevel
* `alc_food_motion_run_2ndLevel_N53.m`: 2nd level GLM 
* `ccsl_general_spm_2ndLevel.m`: In-house function running GLM 2nd level

## Beta extraction 
* `1_extract_roi_mask_NCS.m`
    * Use this code if you don't have roi files
    * I already extracted 24 roi spheres based on NCS Kober, so skipped this one! 
* `2_run_extract_roi_mean`
    * extract roi mean for each sphere 
* `3_compare_peak_voxels`
    * compare results 
