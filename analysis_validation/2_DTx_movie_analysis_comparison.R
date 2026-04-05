############################################ 
rm(list = ls())

# library(knitr)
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
library(lmerTest)

###### Set path & read data ######

# setwd('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_validation/')
setwd("/Users/minakwon/github_repo/project_alcohol_dtx_movie/analysis_validation/")
data_path <- file.path('./processed_data/')
load(file.path(data_path,'MOV_val_movie_data.RData'))
load(file.path(data_path,'MOV_val_image_data.RData'))
load(file.path(data_path,'MOV_val_stim_info.RData'))
save_path <- './2_figures_comparison/'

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
  dplyr::rename(craving = Q0_response,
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

###### plot setting ######
c_palette <- c("#56B4E9", "#E69F00", "#999999")
fontsize <- 16
# source('DTx_movie_VAL_analysis_functions.R')

plot_barplot <- function(DATA, MEASURE, YLABEL, YMAX, ALPHA = 0.05){
  DATA <- DATA %>% 
    mutate(type = ifelse(type == 'movie', 'video', 'image'))%>%
    mutate(type = factor(type, levels = c("image", "video"))) %>%
    # mutate(across(all_of(MEASURE), scale)) %>%  # Standardize MEASURE
    select(c('type', MEASURE, 'stim', 'subjID')) 

  
  
  # Linear mixed-effects model (Y ~ type + (1|subjID) + (1|stim))
  formula <- as.formula(paste(MEASURE, "~ type + (1 | stim) + (1 | subjID)"))
  
  # Fit the linear mixed-effects model using the dynamically created formula
  model <- lmer(formula, data = DATA)
  print('====== Linear mixed-effects model ======')
  print(formula)
  print(summary(model)) # p value of "typemovie" is extracted and annotated at the bar graph
  p_val_type <- coef(summary(model))["typevideo", "Pr(>|t|)"]
  
  # draw bar graph
  p <- DATA %>% ggbarplot(x = 'type', y = MEASURE, fill = 'type', add = "mean_se", size = 1) + 
    scale_fill_manual(values = c(c_palette[2], c_palette[1])) + 
    theme_classic() +
    ylab(YLABEL) +
    xlab('') + 
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize * 1.5, face = 'bold'),
          axis.text.x = element_text(size = fontsize * 1.5, face = 'bold'),
          axis.text.y = element_text(size = fontsize),
          panel.border = element_blank(),  # Remove default panel border
          axis.line = element_line(color = "black", size = 1.5),  # Set color for axis lines
          axis.ticks = element_line(color = "black", size = 1.5),  # Set color for axis ticks
          # plot.title = element_text(size = fontsize * 1.5, face = "bold", hjust = 0.5),  # Center and bold the title
          legend.position = "none") + 
    coord_cartesian(ylim = c(0, YMAX))
  
  
  # Check if p-value is significant and add annotation
  if (p_val_type < ALPHA) {
    max_y <- max(DATA %>% group_by(type) %>% 
                   summarize(mean = mean(eval(parse(text=MEASURE)), na.rm = TRUE)) %>% pull(mean))
    line_y <- max_y* 1.15  # Set the y-position for the line
    asterisk_y <- line_y + 0.2  # Set the y-position for the asterisk
    
    # Add the horizontal line and asterisk
    p <- p + 
      annotate("segment", x = 1, xend = 2, y = line_y, yend = line_y, size = 1) + 
      annotate("text", x = 1.5, y = asterisk_y, label = "*", size = 10, fontface = 'bold')  
  }
  
  # save
  # savename <- paste0("3_1_barplot_byTYPE_", MEASURE, ".png")
  # ggsave(file.path(save_path, savename), width = 5, height=5)
  
  return(p)
}

##########################################
######### averaged by subject ############
##########################################
# data averaging stimuli => 1 response per 1 subject. 
df_movie_avg_subj <- df_movie %>%
  group_by(subjID) %>% 
  dplyr::summarize(craving_mean = mean(craving), 
            craving_sd = sd(craving),
            self_ref_mean = mean(self_ref),
            self_ref_sd = sd(self_ref),
            concentrate_mean = mean(concentrate),
            boring_mean = mean(boring), 
            reason_mean = mean(reason), 
            typicality_mean = mean(typicality),
            like_alc_mean = mean(like_alc),
            like_food_mean = mean(like_food)
            ) %>% 
  inner_join(df_survey, by = 'subjID')



# [1] movie vs. image 
# standardize data
numeric_columns <- sapply(df_concat, is.numeric)
DATA <- df_concat
DATA[, numeric_columns] <- scale(df_concat[, numeric_columns])

DATA$type <- as.factor(DATA$type)

ALPHA = 0.05/4
YMAX = 10
p1 <- plot_barplot(DATA, MEASURE = 'craving', YLABEL = 'craving', YMAX, ALPHA = ALPHA)
p2 <- plot_barplot(DATA, MEASURE = 'concentrate',YLABEL = 'immersion', YMAX, ALPHA = ALPHA)
p3 <- plot_barplot(DATA, MEASURE = 'boring', YLABEL = 'boredom', YMAX, ALPHA = ALPHA)
p4 <- plot_barplot(DATA, MEASURE = 'like_alc', YLABEL = 'preference (alcohol)', YMAX, ALPHA = ALPHA)
a <- grid.arrange(p1, p2, p3, p4, ncol = 4)
savename <- '3_1_barplot_compare_mov_img.png'
ggsave2(file.path(save_path, savename), a, width = 14, height = 4)



