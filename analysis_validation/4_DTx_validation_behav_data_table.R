# Codes to check behavioral data & survey data [Project_alcohol_dtx - watching]
# by Mina Kwon (July, 2024) 
############################################ 
rm(list = ls())
library(devtools)
library(dplyr)
library(tidyverse)


###### Set path & read data ######

# setwd('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_validation/')
setwd("/Users/minakwon/github_repo/project_alcohol_dtx_movie/analysis_validation/")
data_path <- file.path('./processed_data/')
load(file.path(data_path,'MOV_val_movie_data.RData'))
load(file.path(data_path,'MOV_val_image_data.RData'))
load(file.path(data_path,'MOV_val_stim_info.RData'))
save_dir <- './table/'

subj_list <- unique(df_movie$subjID)
subj_list

# MOVIE
#   - | # Q0.방금 시청한 영상을 보고 술 마시고 싶은 정도가 어떻게 변화하였나요?
#   - | # Q1.방금 시청한 영상과 당신이 술 마시는 상황이 얼마나 비슷한가요?
#   - | # Q2. 방금 시청한 영상을 얼마나 몰입(집중)해서 보셨나요?
#   - | # Q3. 방금 시청한 영상을 보는 동안 얼마나 지루했나요?
#   - | # Q4. 방금 시청한 영상에서 등장인물(들)이 술을 마시는 이유를 어떻게 생각하시나요?
#   - | # Q5. 방금 시청한 영상 속 술 마시는 장면이 얼마나 전형적이라고 생각하시나요?
#   - | # Q6.방금 시청한 영상에서 등장인물(들)이 마신 술을 좋아하나요?
#   - | # Q7.방금 시청한 영상에서 등장인물(들)이 먹은 음식을 좋아하나요?(먹은 음식이 없거나, 기억나지 않는다면 '전혀 좋아하지 않는다'로 응답해주세요.)
#   - | # Q8.방금 시청한 영상을 이전에 본 적 있나요? (1: 전혀 본 적 없다; 2: 일부 장면을 본 적이 있다; 3: 영상 전체를 본 적이 있다.)
df_movie <- df_movie %>%
  filter(!stim %in% c(16)) %>%
  rename(craving = Q0_response,
         self_ref = Q1_response, 
         concentrate = Q2_response, 
         boring = Q3_response,
         reason = Q4_response,
         typicality = Q5_response,
         like_alc = Q6_response,
         like_food = Q7_response,
         seen_before = Q8_response
  ) %>%
  dplyr::select(c(subjID, stim, craving, self_ref, concentrate, boring, reason, typicality, like_alc, like_food, seen_before)) %>%
  mutate(type = 'movie',
         stim = as.factor(stim))

# IMAGE
#   - | # Q0.방금 전 사진을 보고 술 마시고 싶은 정도가 어떻게 변화하였나요?
#   - | # Q1.방금 전 사진을 얼마나 몰입(집중)해서 보셨나요?
#   - | # Q2.방금 전 사진을 보는 동안 얼마나 지루했나요?
#   - | # Q3.방금 전 사진 속 술을 좋아하나요?
df_image <- df_image %>% 
  filter(!stim %in% c(16)) %>%
  rename(craving = Q0_response,
         concentrate = Q1_response,
         boring = Q2_response, 
         like_alc = Q3_response
  ) %>%
  dplyr::select(c(subjID, stim, craving, concentrate, boring, like_alc)) %>%
  mutate(type = 'image',
         stim = as.factor(stim))

# survey data
survey_path <- file.path(data_path, 'MOV_val_survey_results.csv')
df_survey <- read.csv(survey_path, sep = ',', header = TRUE) %>%
  mutate(age = 2023-birth_year) %>%
  mutate(alc_group = ifelse(AUDIT.K < 15, 'low-risk', 
                            ifelse(AUDIT.K >= 15, 'high-risk', NA))) %>%
  mutate(alc_group = ordered(alc_group, levels = c("low-risk", "high-risk")))

# concat movie+image+survey
df_concat <- rbind(
  df_movie %>% dplyr::select(subjID, type, stim, craving, concentrate, boring, like_alc),
  df_image %>% dplyr::select(subjID, type, stim, craving, concentrate, boring, like_alc)
) %>% 
  arrange(subjID, type, stim) %>%
  inner_join(stim_info, by = 'stim') %>%
  inner_join(df_survey, by = 'subjID') 

df_concat_movie <- df_movie %>% arrange(subjID, type, stim) %>%
  inner_join(stim_info, by = 'stim') %>%
  inner_join(df_survey, by = 'subjID')


###### Set path & read data ######

library(stringr)

# save_path 
subj_list <- unique(
  df_survey$subjID)

########################################################################
######################## Behavioral data ###############################
########################################################################
###### Check distribution #####
df_concat_survey <- df_survey
columns_cont <- c("age", "educationn_year",
                  "AUDIT.K", "PACS.K", 
                  "K.BDI.2", "STAI.S", "STAI.T", "BIS.11")

summary_table <- data.frame(matrix(ncol = 3, nrow = length(columns_cont)))
colnames(summary_table) <- c('measure','mean [95% CI]', 'SD')

for (m in 1:length(columns_cont)){
  measure <- columns_cont[m]
  measure_mean <- mean(df_concat_survey %>% pull(measure))
  measure_sd <- sd(df_concat_survey %>% pull(measure))
  
  
  error_margin <- 1.96 * (measure_sd / sqrt(length(subj_list)))
  lower_ci <- measure_mean - error_margin
  upper_ci <- measure_mean + error_margin
  
  summary_table[m, 'measure'] <- measure
  summary_table[m, 'mean [95% CI]'] <- paste0(round(measure_mean, 2), ' [', round(lower_ci, 2), ', ', round(upper_ci,2),']')
  summary_table[m, 'SD'] <- round(measure_sd, 2)
}

summary_table

savename <- file.path(save_dir, paste0("summary_table_N", length(subj_list),".csv"))
write.csv(summary_table, savename, row.names = TRUE)  # row.names = TRUE includes row names

# CHECK AUDIT #

### CHECK AUDIT ###
FONTSIZE = 18

draw_hist <- function(DATA, BEHAV, TITLE, X_LABEL, BIN_W){
  ggplot(DATA, aes_string(x = BEHAV)) +
    geom_histogram(binwidth = BIN_W, fill = "grey", color = "black", linewidth = 1) +
    labs(title = TITLE,
         x = X_LABEL,
         y = "Frequency") +
    theme_minimal() +
    theme(
      panel.grid = element_blank(),       # Remove grid lines
      panel.border = element_blank(),     # Remove panel border
      axis.line = element_line(),         # Add axis lines for bottom and left
      axis.line.x = element_line(size = 1.5),  # Customize bottom axis line
      axis.line.y = element_line(size = 1.5),  # Customize left axis line
      axis.ticks = element_line(size = 1.5),   # Add ticks for better visibility
      axis.ticks.length = unit(3, "pt"),        # Adjust tick length
      plot.title = element_text(size = FONTSIZE, face = "bold", hjust = 0.5), # Increase title font size
      axis.title = element_text(size = FONTSIZE),    # Increase axis title font size
      axis.text = element_text(size = FONTSIZE-2)      # Increase axis tick label font size
    )
  savename = paste0('histogram_', BEHAV, '.png')
  savepath = file.path('./figures_stim15/', savename)
  ggsave2(savepath, width = 8, height = 5)
}

DATA <- df_concat_survey
BEHAV = 'AUDIT.K'
TITLE = 'Alcohol Use Disorder Identification Test (AUDIT)'
X_LABEL = 'AUDIT score'
BIN_W = 3
draw_hist(DATA, BEHAV, TITLE, X_LABEL, BIN_W)

df_concat_survey %>% filter(AUDIT.K <= 3) %>% pull(subjID)
df_concat_survey %>% filter(AUDIT.K > 10) %>% pull(subjID)
