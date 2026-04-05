###### Set path & read data ######
rm(list = ls())
# local 
# setwd("/Users/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/")
# server 
setwd('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_spm/beta_extraction/')

# Get the behavioral data (created using '2_DTx_movie_all_behav_data.R')
# source('../../analysis_mri/0_behav_data_preprocess/2_DTx_movie_all_behav_data.R')
filename = '../../analysis_mri/0_behav_data_preprocess/processed_data/df_all_pca_N58_filtered_sleep_motion.csv'
df_all <- read.csv(filename)


# spm data
filename = '/data2/project_alcohol_dtx/BIDS_total/derivatives/glm_spm_ccsl_N58_b_motion/lev-1st/beta_extracted/beta_con_0003-N58.csv'
df_beta <- read.csv(filename) %>% rename(subjID = Row)
filename = '/data2/project_alcohol_dtx/BIDS_total/derivatives/glm_spm_ccsl_N58_b_motion/lev-1st/beta_extracted_spm_based/beta_con_0003-N58.csv'
df_beta_spm_based <- read.csv(filename) %>% rename(subjID = Row)

# Update dataframe so that alc_group <- alc_group_audit
alc_crit <- 'DSM.5_score'
# df_all <- df_all %>% mutate(alc_group = alc_group_audit)

source('../../analysis_mri/0_behav_functions.R')
# save_path 
subj_list <- unique(df_all$subjID)
save_path <- '/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_spm/beta_extraction/mediation_results'

if (!file.exists(save_path)) {
  # If not, create the folder
  dir.create(save_path)
  print(paste("Folder created:", save_path))
} else{
  print('Folder already exists')
}

##############################################################################
##############################################################################
# 0. Behavioral craving 
# => (figure) "1_compare_craving_n30.pdf" [CATEGORICAL] => DOES NOT apply to PCA 
# MEASURE <- 'craving'
# DATA <- df_all
# plot_barplot_by_group(DATA, MEASURE, alc_crit, YLAB = 'craving') #+ ylim(-10, 10)
# 
# MEASURE <- 'self_ref'
# DATA <- df_all
# plot_barplot_by_group(DATA, MEASURE, alc_crit, YLAB = 'self relatedness') #+ ylim(0, 10)

# 1. correlation (mean craving & addiction severity)
df_mean <- df_all %>% dplyr::select(subjID, craving, self_ref, DSM.5_score) %>% 
  group_by(subjID, DSM.5_score) %>% 
  summarise(mean_craving = mean(craving), 
            mean_self_ref = mean(self_ref)
            ) %>%
  ungroup() %>%
  mutate(subjID = as.character(subjID),
         DSM.5_score = as.numeric(DSM.5_score))


df_concat <- inner_join(df_mean, df_beta, by = 'subjID')
df_concat <- inner_join(df_concat, df_beta_spm_based, by = 'subjID')
beta_columns <- colnames(df_concat %>% dplyr::select(starts_with('b_motion_alc_vs_food')))
################################################################################
################################### Mediation model ############################
################################################################################
DATA <- df_concat

################################################################################
################################################################################ 다시 돌려~~~~~~~~~~
# DSM => self-ref => [beta]
X_colname <- 'DSM.5_score'
M_colname <- 'mean_self_ref'

for (beta in beta_columns){
  Y_colname <- beta
  rlt <- run_mediation_analysis(DATA, X_colname, Y_colname, M_colname, save_path = save_path, n_bootstrap = 1000)
}
# RERUN SIGNIFICANT MODEL with more bootstrap: "[Y: b_motion_alc_vs_food_3mm_Sup_Parietal_R_roi] ~ [M: mean_self_ref] + [X: DSM.5_score]"
Y_colname = 'b_motion_alc_vs_food_3mm_Sup_Parietal_R_roi'
rlt <- run_mediation_analysis(DATA, X_colname, Y_colname, M_colname, SAVE_csv = 1, save_path = save_path)

Y_colname = 'b_motion_alc_vs_food_5mm_Right_Angular_Gyrus_roi'
rlt <- run_mediation_analysis(DATA, X_colname, Y_colname, M_colname, save_path = save_path)

################################################################################
# DSM => [beta] =>  self-ref
X_colname <- 'DSM.5_score'
Y_colname <- 'mean_self_ref'

for (beta in beta_columns){
  M_colname <- beta
  rlt <- run_mediation_analysis(DATA, X_colname, Y_colname, M_colname, save_path = save_path, n_bootstrap = 1000)
}

# RERUN SIGNIFICANT MODEL with more bootstrap: "[Y: b_motion_alc_vs_food_3mm_Sup_Parietal_R_roi] ~ [M: mean_self_ref] + [X: DSM.5_score]"
Y_colname = 'b_motion_alc_vs_food_3mm_Sup_Parietal_R_roi'
rlt <- run_mediation_analysis(DATA, X_colname, Y_colname, M_colname, save_path = save_path)

################################################################################
# DSM => [beta] => craving
X_colname <- 'DSM.5_score'
Y_colname <- 'mean_craving'

for (beta in beta_columns){
  M_colname <- beta
  rlt <- run_mediation_analysis(DATA, X_colname, Y_colname, M_colname, save_path = save_path, n_bootstrap = 1000)
}
# => non of these are significant


