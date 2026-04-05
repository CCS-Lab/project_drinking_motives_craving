# Codes to check behavioral data & survey data [Project_alcohol_dtx - watching]
# by Mina Kwon (July, 2024) 

###### Set path & read data ######
rm(list = ls())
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
# setwd('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/0_behav_data_preprocess/')
setwd('/Users/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/0_behav_data_preprocess/')

# Get the behavioral data (created using '2_DTx_movie_all_behav_data.R')
source('2_DTx_movie_all_behav_data.R')
# Get the function! 
source('DTx_movie_analysis_functions.R')

# save_path 
subj_list <- unique(
  df_concat_survey$subjID)
save_dir <- './table/'

if (!file.exists(save_dir)) {
  # If not, create the folder
  dir.create(save_dir)
  print(paste("Folder created:", save_dir))
} else{
  print('Folder already exists')
}

########################################################################
######################## Behavioral data (N = 61) ######################
########################################################################
###### Check distribution #####
columns_cont <- c("age", "education",
                  "AUDIT.K", "PACS.K", "DSM.5_score", 
                  "BDI", "STAI.S", "STAI.S", "BIS")
columns_cate <- c("gender")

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


summary_table_behav <- summary_table

########################################################################
######################## Neural data (N = 53) #########################
########################################################################
neural_subj_file <- read.csv('./processed_data/df_all_pca_N53_filtered_sleep_motion.csv')
neural_subj_list <- unique(neural_subj_file$subjID)

df_concat_survey_neural <- df_concat_survey %>% filter(subjID %in% neural_subj_list)

###### Check distribution #####
columns_cont <- c("age", "education",
                  "AUDIT.K", "PACS.K", "DSM.5_score", 
                  "BDI", "STAI.S", "STAI.S", "BIS")
columns_cate <- c("gender")

summary_table <- data.frame(matrix(ncol = 3, nrow = length(columns_cont)))
colnames(summary_table) <- c('measure','mean [95% CI]', 'SD')

for (m in 1:length(columns_cont)){
  measure <- columns_cont[m]
  measure_mean <- mean(df_concat_survey_neural %>% pull(measure))
  measure_sd <- sd(df_concat_survey_neural %>% pull(measure))
  
  
  error_margin <- 1.96 * (measure_sd / sqrt(length(subj_list)))
  lower_ci <- measure_mean - error_margin
  upper_ci <- measure_mean + error_margin
  
  summary_table[m, 'measure'] <- measure
  summary_table[m, 'mean [95% CI]'] <- paste0(round(measure_mean, 2), ' [', round(lower_ci, 2), ', ', round(upper_ci,2),']')
  summary_table[m, 'SD'] <- round(measure_sd, 2)
}

summary_table

savename <- file.path(save_dir, paste0("summary_table_N", length(neural_subj_list),".csv"))
write.csv(summary_table, savename, row.names = TRUE)  # row.names = TRUE includes row names

summary_table_neural <- summary_table


########################################################################
######################## both #########################
########################################################################
df_concat_survey_neural <- df_concat_survey %>% filter(subjID %in% neural_subj_list)

###### Check distribution #####
columns_cont <- c("age", "education",
                  "AUDIT.K", "PACS.K", "DSM.5_score", 
                  "BDI", "STAI.S", "STAI.T", "BIS")
columns_cate <- c("gender")

summary_table <- data.frame(matrix(ncol = 7, nrow = length(columns_cont)))
colnames(summary_table) <- c('measure','behav_mean [95% CI]', 'behav_SD', 'neural_mean [95% CI]', 'neural_SD', 't', 'p-value')

for (m in 1:length(columns_cont)){
  measure <- columns_cont[m]
  behav_data <- df_concat_survey %>% pull(measure)
  measure_mean <- mean(behav_data)
  measure_sd <- sd(behav_data)
  
  error_margin <- 1.96 * (measure_sd / sqrt(length(subj_list)))
  lower_ci <- measure_mean - error_margin
  upper_ci <- measure_mean + error_margin
  
  summary_table[m, 'measure'] <- measure
  summary_table[m, 'behav_mean [95% CI]'] <- paste0(round(measure_mean, 2), ' [', round(lower_ci, 2), ', ', round(upper_ci,2),']')
  summary_table[m, 'behav_SD'] <- round(measure_sd, 2)
  
  

  neural_data <- df_concat_survey_neural %>% pull(measure)
  measure_mean <- mean(neural_data)
  measure_sd <- sd(neural_data)
  
  error_margin <- 1.96 * (measure_sd / sqrt(length(neural_subj_list)))
  lower_ci <- measure_mean - error_margin
  upper_ci <- measure_mean + error_margin
  
  summary_table[m, 'measure'] <- measure
  summary_table[m, 'neural_mean [95% CI]'] <- paste0(round(measure_mean, 2), ' [', round(lower_ci, 2), ', ', round(upper_ci,2),']')
  summary_table[m, 'neural_SD'] <- round(measure_sd, 2)
  
  # t-test
  
  t_test_result <- t.test(behav_data, neural_data, paired = FALSE, var.equal = FALSE)
  summary_table[m, 't'] <- round(t_test_result$statistic, 2)
  summary_table[m, 'p-value'] <- round(t_test_result$p.value, 3)
  
}

summary_table

savename <- file.path(save_dir, paste0("summary_table_compare.csv"))
write.csv(summary_table, savename, row.names = TRUE)  # row.names = TRUE includes row names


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
  savepath = file.path('./figures/', savename)
  ggsave2(savepath, width = 8, height = 5)
  }

DATA <- df_concat_survey
BEHAV = 'AUDIT.K'
TITLE = 'Alcohol Use Disorder Identification Test (AUDIT)'
X_LABEL = 'AUDIT score'
BIN_W = 3
draw_hist(DATA, BEHAV, TITLE, X_LABEL, BIN_W)

BEHAV = 'DSM.5_score'
TITLE = 'DSM-5 AUD symptoms'
X_LABEL = 'number of AUD symptoms'
BIN_W = 1
draw_hist(DATA, BEHAV, TITLE, X_LABEL, BIN_W)


df_concat_survey %>% filter(AUDIT.K <= 3) %>% pull(subjID)
length(df_concat_survey %>% filter(AUDIT.K > 10) %>% pull(subjID))




hist(df_concat_survey$DSM.5_score)
length(df_concat_survey %>% filter(DSM.5_score < 2) %>% pull(subjID))
