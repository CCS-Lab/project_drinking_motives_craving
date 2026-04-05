############################################ 
rm(list = ls())

library(knitr)
library(devtools)
library(readr)
library(dplyr)
library(ggplot2)
library(ggsignif)
library(purrr)
library(tidyverse)
# library(grid)
# library(gridExtra)
# library(cowplot) # for ggsave2


###### Set path ######
# setwd('/home/minakwon/github_repo/project_alcohol_dtx/Movie_watching/')
setwd('/home/minakwon/github_repo/project_alcohol_dtx/Movie_watching/')

data_path <- file.path('./data/behav/')

image_data_list_tmp <- list.files(data_path, pattern = 'image*')
movie_data_list_tmp <- list.files(data_path, pattern = 'movie*')

pilot <- c()
pilot <- c('MOV23999')
pilot <- c('MOV23999', 'MOV23998', 'MOV23001', 'MOV23002')

###### function ######
read_dat <- function(sub_file_path){
  dat <- read.csv(sub_file_path, sep = ',', header = TRUE) 
  # dplyr::filter(condition != 0) %>%
  # mutate(condition = ifelse(condition == 1, 1, 
  #                           ifelse(condition == -1, 0, NaN))) %>%
  # mutate(condition = as.factor(condition))
  
  return(dat) 
}


###### stimuli information ######
stim_info_path <- file.path('./movies/stimuli_info.csv')
stim_info <- read_dat(stim_info_path) %>%
  select(!c("Types.of.food", "Location", "summary")) %>%
  mutate(stim = str_split(stim, 'alc', simplify=T)[,2]) %>%
  mutate(stim = as.factor(stim)) %>% 
  mutate(food = ifelse(food == 0, 'no food', 
                       ifelse(food == 1, 'food', NA)))
    

###### Select file ######
movie_data_list <- c()
for (f in movie_data_list_tmp){
  subj = strsplit(strsplit(f, split = 'sub-')[[1]][2], split = '_data')[[1]][1]
  if (!subj %in% pilot){
    # subject_dir_list <- append(subject_dir_list, subj)
    movie_data_list <- append(movie_data_list, f)
  }
}

image_data_list <- c()
for (f in image_data_list_tmp){
  subj = strsplit(strsplit(f, split = 'sub-')[[1]][2], split = '_data')[[1]][1]
  if (!subj %in% pilot){
    # subject_dir_list <- append(subject_dir_list, subj)
    image_data_list <- append(image_data_list, f)
  }
}

n_subj_movie <- length(movie_data_list)
n_subj_image <- length(image_data_list)
if (n_subj_movie != n_subj_image){
  stop("Check subjects - subject number does not match")
}

###### Read file ######
df_movie <- data.frame()
for (s in 1:n_subj_movie){
  sub_file_path <- file.path(data_path, movie_data_list[s])
  print(movie_data_list[s])
  dat <- read_dat(sub_file_path) %>%
    mutate(stim = str_split(movie, '.mp4', simplify=T)[,1]) %>%
    mutate(stim = str_split(stim, 'alc', simplify=T)[,2]) %>%
    mutate(stim = as.integer(stim))
  
  
  df_movie <- rbind(df_movie, dat)
}
df_movie <- df_movie %>% 
  select(!c('X')) %>% 
  rename(subjID = subject)


df_image <- data.frame()
for (s in 1:n_subj_image){
  sub_file_path <- file.path(data_path, image_data_list[s])
  
  print(image_data_list[s])
  
  dat <- read_dat(sub_file_path) %>%
    mutate(image = str_replace(image, pattern = '.png', replacement = '')) %>%
    mutate(stim = str_split(image, '_', simplify=T)[,1]) %>%
    mutate(stim = str_split(stim, 'alc', simplify=T)[,2]) %>%
    mutate(stim = as.integer(stim))
  
  df_image <- rbind(df_image, dat)
}
df_image <- df_image %>% 
  select(!c('X')) %>% 
  rename(subjID = subject)



# save dataframe
save(stim_info, file = "./analysis/processed_data/MOV_val_stim_info.RData")
save(df_movie, file = "./analysis/processed_data/MOV_val_movie_data.RData")
save(df_image, file = "./analysis/processed_data/MOV_val_image_data.RData")




