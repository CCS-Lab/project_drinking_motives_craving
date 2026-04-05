############################################ 
rm(list = ls())

library(devtools)
library(readr)
library(dplyr)
library(ggplot2)
library(ggsignif)
library(purrr)
library(tidyverse)

###### Set path ####### local 
# current_dir = getwd()
# if (str_ends(current_dir, 'Movie_watching') == FALSE){
#   if (str_ends(current_dir, '0_behav_data_preprocess') == TRUE){
#     setwd('../../')
#   }
#   if (str_ends(current_dir, 'analysis_mri') == TRUE){
#     setwd('../')
#   }
# }

# server 
setwd('/home/minakwon/github_repo/project_alcohol_dtx_movie/')

# data_path <- file.path('./data/fMRI/')
# data_path <- file.path('../project_alcohol_dtx/Movie_watching/data/fMRI/')
data_path <- file.path('/data2/project_alcohol_dtx/codes_backup/project_alcohol_dtx/Movie_watching/data/fMRI/')
movie_data_list_tmp <- list.files(data_path, pattern = '^movie')

pilot <- c('ALC000', 'ALC998', 'ALC997', 'ALC996', 'ALC999')
outlier <- c('ALC018', 'ALC067') #018: no dsm-5 / 067: responded 0 for every craving Q

###### function ######
read_dat <- function(sub_file_path){
  dat <- read.csv(sub_file_path, sep = ',', header = TRUE) 
  return(dat) 
}


###### stimuli information ######
# stim_info_path <- file.path('../project_alcohol_dtx/Movie_watching/movies/stimuli_info.csv')
stim_info_path <- file.path('/data2/project_alcohol_dtx/codes_backup/project_alcohol_dtx/Movie_watching/movies/stimuli_info.csv')
stim_info <- read_dat(stim_info_path) %>%
  select(!c("Types.of.food", "Location", "summary")) %>%
  mutate(stim = str_split(stim, 'alc', simplify=T)[,2]) %>%
  mutate(movie = paste0('mov', stim)) %>% 
  mutate(stim = as.factor(stim)) %>% 
  mutate(food = ifelse(food == 0, 'no food', 
                       ifelse(food == 1, 'food', NA)))
    

###### Select file ######
movie_data_list <- c()
subj_list <- c()
for (f in movie_data_list_tmp){
  subj = strsplit(strsplit(f, split = 'sub-')[[1]][2], split = '_data')[[1]][1]
  if (!(subj %in% pilot) & !(subj %in% outlier)) {
    # subject_dir_list <- append(subject_dir_list, subj)
    movie_data_list <- append(movie_data_list, f)
    subj_list <- append(subj_list, subj)
  }
}

subj_list <- unique(subj_list)
n_subj_movie <- length(subj_list)
if (length(movie_data_list) == 2 * length(subj_list)){
  print('files and Nsubj matched')
}

n_files_movie <- length(movie_data_list)

###### Read file ######
df_movie <- data.frame()
for (mov in movie_data_list){
  sub_file_path <- file.path(data_path, mov)

  dat <- read_dat(sub_file_path) %>%
    mutate(movie = str_split(movie, '.mp4', simplify=T)[,1]) %>%
    mutate(movie = str_split(movie, 'alc', simplify=T)[,2]) %>%
    mutate(movie = paste0('mov', movie)) %>% 
    mutate(movie_order = 7 * (run-1) + block) %>% 
    mutate(reversed = 0)
  
  # Check if subjectID matches the filename! 
  if (unique(dat$subject) != strsplit(strsplit(sub_file_path, 'sub-')[[1]][2], '_data')[[1]][1]){
    print(sprintf('**** %s: CHECK SUBJID ****', mov))
  }
  
  # If "reversed" in the filename, reverse the Question 
  if (grepl("reversed", mov)) {
    print(paste('****', mov, '****'))
    dat_rev <- dat
    dat <- dat_rev %>% 
      mutate(reversed = 1)
    dat$Q0_Question_onset <- dat_rev$Q1_Question_onset
    dat$Q0_response <- dat_rev$Q1_response
    dat$Q0_response_time <- dat_rev$Q1_response_time
    dat$Q0_response_timepoint <- dat_rev$Q1_response_timepoint
    dat$Q0_startpoint <- dat_rev$Q1_startpoint
    
    dat$Q1_Question_onset <- dat_rev$Q0_Question_onset
    dat$Q1_response <- dat_rev$Q0_response
    dat$Q1_response_time <- dat_rev$Q0_response_time
    dat$Q1_response_timepoint <- dat_rev$Q0_response_timepoint
    dat$Q1_startpoint <- dat_rev$Q0_startpoint
  }
  df_movie <- rbind(df_movie, dat)
}

df_movie <- df_movie %>% 
  select(!c('X')) %>% 
  rename(subjID = subject) %>%
  filter(!subjID %in% pilot) 

# save dataframe
save(stim_info, file = "./analysis_mri/0_behav_data_preprocess/processed_data/MOV_fMRI_stim_info.RData")
save(df_movie, file = sprintf("./analysis_mri/0_behav_data_preprocess/processed_data/MOV_fMRI_movie_data_n%d.RData", n_subj_movie))

write.csv(df_movie, file = sprintf("./analysis_mri/0_behav_data_preprocess/processed_data/MOV_fMRI_movie_data_n%d.csv", n_subj_movie), row.names = FALSE)



