# Mina Kwon (Jan 17, 2024)
# Type Source('2_DTx_movie_all_behav_data.R') to call this environment. 

#############################################################
################# Description of Dataframes #################
#############################################################

###### Data combined ######
# df_all: df_movie + df_survey_visit2 + df_survey_visit1 | subj_list 
# df_concat_visit2: df_movie + df_survey_visit2 (data from visit2) | subj_list_visit2
# df_concat_survey: df_survey_visit1 + df_survey_visit2 | subj_list_survey

###### Individual data ######
# stim_info: information about stimuli
# df_survey_visit1: survey from visit1 (survey_visit1 + survey_visit1_A) | subj_list_survey_visit1
# df_survey_visit2: survey from visit2 | subj_list_survey_visit2
# df_movie: movie data with only the behavioral response | subj_list_movie
# df_movie_org: movie data with other timepoints 

#############################################
################# Settings  #################
#############################################

rm(list = ls())
library(devtools)
library(readr)
library(dplyr)
library(ggplot2)
library(ggsignif)
library(purrr)
library(tidyverse)
library(ggpubr)
library(cowplot)
library(gridExtra)
library(grid)
library(stringr)

# local 
# current_dir = getwd()
# if (str_ends(current_dir, '0_behav_data_preprocess') == FALSE){
#   if (str_ends(current_dir, 'project_alcohol_dtx_movie') == TRUE){
#     setwd(file.path(getwd(), 'analysis_mri/0_behav_data_preprocess/'))   
#   }
#   if (str_ends(current_dir, 'analysis_mri') == TRUE){
#     setwd(file.path(getwd(), '0_behav_data_preprocess/'))   
#   }
# }


# server 
setwd('/Users/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/0_behav_data_preprocess/')

# setwd('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/0_behav_data_preprocess/')

##############################################
################# Read Data  #################
##############################################
data_path <- file.path('./processed_data')

# data_path <- file.path('./processed_data')
load(file.path(data_path,'MOV_fMRI_movie_data_n61.RData')) # load "df_movie"
df_movie <- df_movie %>%
  mutate(subjID = paste0('sub-', subjID))

# Rename the original movei data and Remove the variable with the old name (to prevent confusion)
df_movie_org <- df_movie
rm(df_movie) 

load(file.path(data_path,'MOV_fMRI_stim_info.RData')) # load "stim_info"

survey_visit2_path <- file.path(data_path, 'MOV_fMRI_survey_results_n64.csv')
survey_visit1_path <- file.path(data_path, 'VISIT1_survey_results_n69.csv')
first_person_pronoun_path <- file.path('../3_voice_data_preprocess/first_person_pronouns_N61.csv')
# Subject list 
subj_list_movie <- unique(df_movie_org$subjID)
subj_list_movie
length(subj_list_movie)

outlier_list <- c()

########################################################
################# Data Pre-processing  #################
########################################################
# MOVIE
#   - | # Q0.방금 시청한 영상을 보고 술 마시고 싶은 정도가 어떻게 변화하였나요?
#   - | # Q1.방금 시청한 영상과 당신이 술 마시는 상황이 얼마나 비슷한가요?
df_movie <- df_movie_org %>%
  rename(craving = Q0_response,
         self_ref = Q1_response
         ) %>%
  dplyr::select(c(subjID, movie, movie_order, craving, self_ref)) %>%
  mutate(movie = as.factor(movie))

# survey data (fMRI) 
df_survey_visit2 <- read.csv(survey_visit2_path, sep = ',', header = TRUE) %>%
  mutate(subjID = paste0('sub-', subjID)) %>%
  # [visit 2] AUDIT.K based
  mutate(alc_group_audit = ifelse(AUDIT.K < 15, 'low-risk', 
                                  ifelse(AUDIT.K >= 15, 'high-risk', NA))) %>%
  mutate(alc_group_audit = ordered(alc_group_audit, levels = c("low-risk", "high-risk"))) %>%
  
  # [visit 2] PACS.K based
  mutate(alc_group_pacs = ifelse(PACS.K < 15, 'low-risk', 
                                 ifelse(PACS.K >= 15, 'high-risk', NA))) %>%
  mutate(alc_group_pacs = ordered(alc_group_pacs, levels = c("low-risk", "high-risk")))
  # mutate(age = 2023-birth_year)

df_first_person_pronoun <- read.csv(first_person_pronoun_path, sep = ',', header = TRUE)

subj_list_survey_visit2 <- unique(df_survey_visit2$subjID)
subj_list_survey_visit2

if (length(subj_list_movie) != length(subj_list_survey_visit2)){
  print(sprintf('%i subject missing from movie compared to survey', length(subj_list_survey_visit2)-length(subj_list_movie)))
}

#######################################################
################# Combine dataframes  #################
#######################################################
# concat movie+survey (visit 2)
df_concat_visit2 <- df_movie %>%
  mutate(movie_num = as.integer(gsub("mov", "", movie))) %>%  # Extract numeric part of the movie column
  arrange(subjID, movie_num) %>%  # Sort by subjID and the numeric part of movie
  dplyr::select(-movie_num) %>%  # Remove the temporary movie_num column
  inner_join(stim_info, by = 'movie') %>%
  inner_join(df_survey_visit2, by = 'subjID')

# df_concat_visit2 <- df_movie %>% arrange(subjID, movie) %>%
#   inner_join(stim_info, by = 'movie') %>%
#   inner_join(df_survey_visit2, by = 'subjID')

subj_list_visit2 <- unique(df_concat_visit2$subjID)

# survey data (Visit1) 
# surveys: AUDIT1,BDI,BAI,BIS,SOCRATES,PSQI
# test: VCI,PRI,WMI,PSI, IQ
# info: sex, gender, age, brithdate, marriage, education, job, job_pre, economic, psych_diagnosis
df_survey_visit1 <- read.csv(survey_visit1_path, sep = ',', header = TRUE) %>% 
  mutate(subjID = paste0('sub-', subjID)) %>%
  filter(subjID %in% subj_list_survey_visit2 ) %>% 
  # mutate(PSQI = as.numeric(PSQI)) %>%
  rename(AUDIT1 = AUDIT) %>% 
  # AUDIT-K 
  mutate(alc_group_audit_visit1 = ifelse(AUDIT1 < 15, 'low-risk', 
                            ifelse(AUDIT1 >= 15, 'high-risk', NA))) %>%
  mutate(alc_group_audit_visit1 = ordered(alc_group_audit_visit1, levels = c("low-risk", "high-risk"))) %>%
  
  # [visit 1] DSM-5 based 
  # (0-6: no/mild/moderate AUD | 6-11: severe AUD)
  # => corresponding to DSM.5_AUD (999,1 | 2,3)
  mutate(alc_group_dsm5_severe = ifelse(DSM.5_score < 6, 'low-risk', 
                                      ifelse(DSM.5_score >= 6, 'high-risk', NA))) %>%
  mutate(alc_group_dsm5_severe = ordered(alc_group_dsm5_severe, levels = c("low-risk", "high-risk"))) %>%

  # [visit 1] DSM-5 based 
  # (0-3: no/mild AUD | 4-11: moderate/severe AUD)
  # => corresponding to DSM.5_AUD (999,1 | 2,3)
  mutate(alc_group_dsm5_moderate = ifelse(DSM.5_score < 4, 'low-risk', 
                                          ifelse(DSM.5_score >= 4, 'high-risk', NA))) %>%
  mutate(alc_group_dsm5_moderate = ordered(alc_group_dsm5_moderate, levels = c("low-risk", "high-risk"))) %>%
  
  # [visit 1] DSM-5 based 
  # (0-1: no AUD | 2-11: mild/moderate/severe AUD)
  # => corresponding to DSM.5_AUD (999,1 | 2,3)
  mutate(alc_group_dsm5_mild = ifelse(DSM.5_score < 2, 'low-risk', 
                                        ifelse(DSM.5_score >= 2, 'high-risk', NA))) %>%
  mutate(alc_group_dsm5_mild = ordered(alc_group_dsm5_mild, levels = c("low-risk", "high-risk"))) %>%
  
  
  # The actual category
  mutate(alc_group_dsm5 = ifelse(DSM.5_score < 2, 'non', 
                                 ifelse(DSM.5_score < 4, 'mild',
                                        ifelse(DSM.5_score < 6, 'moderate',
                                               ifelse(DSM.5_score >= 6, 'severe', NA)))))



subj_list_survey_visit1 <- unique(df_survey_visit1$subjID)
subj_list_survey_visit1
length(subj_list_survey_visit1)


## Check subjects that are missing 
# - ALC018: No visit1 
# - ALC040, ALC043: Visit1 data not uploaded yet 

# Check subject list 
if (length(subj_list_survey_visit2 > subj_list_survey_visit1)){
  ans <- setdiff(subj_list_survey_visit2, subj_list_survey_visit1)
  print('Not in Visit1:')
  print(ans)
} else{
  abs <- setdiff(subj_list_survey_visit1, subj_list_survey_visit2)
  print('Not in Visit2:')
  print(ans)
}


# concat movie+survey
df_all <- df_concat_visit2 %>%
  inner_join(df_survey_visit1, by = 'subjID') %>%
  inner_join(df_first_person_pronoun, by = 'subjID')

subj_list <- unique(df_all$subjID)
print(paste0('df_all: N = ', length(subj_list)))

# concat surveys (visit1 + visit2) & add alc_group variables 
df_concat_survey <- df_survey_visit2 %>%
  inner_join(df_survey_visit1, by = 'subjID') %>%
  filter(subjID %in% subj_list)


################################################
#################### etc #######################
################################################

# plot setting
c_palette <- c("#56B4E9", "#E69F00", "#999999")
fontsize <- 16


# save if file doesn't exist
save_dir = './processed_data'
save_path = file.path(save_dir, sprintf('df_all_N%i.csv', length(unique(df_all$subjID))))
if (!file.exists(save_path)) {
  write.csv(df_all, file = save_path, row.names = FALSE)
}

save_path = file.path(save_dir, sprintf('df_concat_survey_N%i.csv', length(unique(df_concat_survey$subjID))))
if (!file.exists(save_path)) {
  write.csv(df_concat_survey, file = save_path, row.names = FALSE)
}

# Remove unnecessary environments
rm(ans)
rm(data_path)
rm(survey_visit1_path)
rm(survey_visit2_path)

rm(df_survey_visit1)
rm(df_survey_visit2)
rm(df_concat_visit2)

rm(subj_list_movie)
rm(subj_list_survey_visit1)
rm(subj_list_survey_visit2)
rm(subj_list_visit2)

rm(save_dir)
rm(save_path)




