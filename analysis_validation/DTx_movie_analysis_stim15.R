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
library(ggpubr)
library(cowplot)
library(gridExtra)
library(grid)
library(Cairo)

###### Set path & read data ######

# setwd('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_validation/')
setwd("/Users/minakwon/github_repo/project_alcohol_dtx_movie/analysis_validation/")
data_path <- file.path('./processed_data/')
load(file.path(data_path,'MOV_val_movie_data.RData'))
load(file.path(data_path,'MOV_val_image_data.RData'))
load(file.path(data_path,'MOV_val_stim_info.RData'))
save_path <- './figures_stim15/'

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

###### plot setting ######
c_palette <- c("#56B4E9", "#E69F00", "#999999")
fontsize <- 16
source('DTx_movie_VAL_analysis_functions.R')



###### Check distribution #####
# # AUDIT-K 
# Age
DATA = df_survey

file_path <- file.path(save_path, sprintf('0_histogram_age_n%d.png', nrow(DATA)))
CairoPNG(height = 1000, width = 1000, filename = file_path)
# png(height = 1500, width = 1500, filename = file_path)

p <- plot_histogram(DATA, MEASURE = 'age', CUTOFF = mean(DATA$age)) + 
  annotate("text", x = 35, y = 3, label = sprintf("mean=%.2f\n(sd = %.2f)", round(mean(DATA$age),2), round(sd(df_survey$age),2)), color = "red", size = 7)
dev.off()
p


p <- plot_histogram(DATA, MEASURE = 'AUDIT.K', CUTOFF = mean(DATA$AUDIT.K)) + 
  annotate("text", x = 24, y = 2, label = sprintf("mean=%.2f\n(sd = %.2f)", round(mean(DATA$AUDIT.K),2), round(sd(df_survey$AUDIT.K),2)), color = "red", size = 7)
ggsave2(file.path(save_path, sprintf('0_histogram_AUDIT_visit1_n%d.png', nrow(DATA))), width = 5, height=5)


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

###### fig1_check correlation ######
plot_scatterplot(df_movie_avg_subj, "craving_mean", "AUDIT.K") # total significant
plot_scatterplot(df_movie_avg_subj, "craving_mean", "OCDS") # total significant
plot_scatterplot(df_movie_avg_subj, "craving_mean", "OCDS_compulsive") # total significant
plot_scatterplot(df_movie_avg_subj, "craving_mean", "OCDS_obsessisve") # total significant, high +,
plot_scatterplot(df_movie_avg_subj, "craving_mean", "PACS.K") # total significant

plot_scatterplot(df_movie_avg_subj, "craving_mean", "self_ref_mean")
plot_scatterplot(df_movie_avg_subj, "craving_mean", "BIS.11") # total & high significant 
plot_scatterplot(df_movie_avg_subj, "self_ref_mean", "AUDIT.K")
plot_scatterplot(df_movie_avg_subj, "self_ref_mean", "PACS.K")
plot_scatterplot(df_movie_avg_subj, "self_ref_mean", "OCDS")
plot_scatterplot(df_movie_avg_subj, "self_ref_mean", "BIS.11")


# fig1_check correlation for each CONDITION (social / alone )
DATA = df_concat_movie

plot_scatterplot_by_COND(DATA = df_concat_movie, 
                         CONDITION = 'social',
                         COND_1 = 'social',
                         COND_2 = 'alone',
                         MEASURE_1 = "craving_mean",
                         MEASURE_2 = "self_ref_mean")



######  fig2_bar graph (difference of high-low risk) ###### 
# plot_barplot(DATA = df_movie_avg_subj, MEASURE = 'craving_mean')
# plot_barplot(DATA = df_movie_avg_subj, MEASURE = 'AUDIT.K')
# plot_barplot(DATA = df_movie_avg_subj, MEASURE = 'OCDS')
# plot_barplot(DATA = df_movie_avg_subj, MEASURE = 'PACS.K')
# plot_barplot(DATA = df_movie_avg_subj, MEASURE = 'BIS.11')
# plot_barplot(DATA = df_movie_avg_subj, MEASURE = 'self_ref_mean')


## fig3_scatterplot (interaction effect) #
df_avg <- df_concat %>%
  group_by(subjID, type) %>% 
  dplyr::summarize(craving_mean = mean(craving), 
                   craving_sd = sd(craving),
                   concentrate_mean = mean(concentrate),
                   boring_mean = mean(boring), 
                   like_alc_mean = mean(like_alc)
                   ) %>% 
  inner_join(df_survey, by = 'subjID')

MEASURE_1 = 'AUDIT.K'
XLAB = "AUDIT"
plot_scatterplot_fig3(df_avg, MEASURE_1, MEASURE_2 = 'craving_mean', XLAB, YLAB = "craving (mean)")
plot_scatterplot_fig3(df_avg, MEASURE_1, MEASURE_2 = 'concentrate_mean', XLAB, YLAB = "concentration (mean)")
plot_scatterplot_fig3(df_avg, MEASURE_1, MEASURE_2 = 'boring_mean', XLAB, YLAB = "bored (mean)")
plot_scatterplot_fig3(df_avg, MEASURE_1, MEASURE_2 = 'like_alc_mean', XLAB,  YLAB = "preference for liquor (mean)")

## fig4_barplot_compare_mean 
# For PhD proposal 
plot_bar_compare_mean_KOR <- function(MEASURE, YLAB){
  p <- plot_bar_compare_mean(DATA = df_concat, MEASURE = MEASURE) + 
    scale_x_discrete(labels = c('사진', '영상')) + 
    xlab('실험 자극') + 
    ylab(YLAB)
  savename <- sprintf('4_barplot_compare_mov_img_wo_group_KOR_%s.png', MEASURE)
  ggsave2(file.path(save_path, savename), p, width = 14/4, height = 4)
  
  return(p)
}

p1 <- plot_bar_compare_mean_KOR(MEASURE = 'craving', YLAB = '알코올 갈망')
p2 <- plot_bar_compare_mean_KOR(MEASURE = 'concentrate', YLAB = '집중(몰입) 수준')
p3 <- plot_bar_compare_mean_KOR(MEASURE = 'boring', YLAB = '지루함')
p4 <- plot_bar_compare_mean_KOR(MEASURE = 'like_alc', YLAB = '해당 알코올 선호도')
a <- grid.arrange(p1, p2, p3, p4, ncol = 4)
savename <- '4_barplot_compare_mov_img_wo_group_KOR.png'
ggsave2(file.path(save_path, savename), a, width = 14, height = 4)


# movie vs. image (Korean)
plot_bar_compare_mean_TYPE_ver2_KOR <- function(MEASURE, YLAB){
  p <- plot_bar_compare_mean_TYPE_ver2(DATA = df_concat, MEASURE = MEASURE) + 
    scale_x_discrete(labels = c('사진', '영상')) + 
    xlab('실험 자극') + 
    ylab(YLAB)
  
  savename <- sprintf('4_barplot_compare_mov_img_v2_KOR_%s.png', MEASURE)
  ggsave2(file.path(save_path, savename), p, width = 14/4, height = 4)
  return(p)
}
    
p1 <- plot_bar_compare_mean_TYPE_ver2_KOR(MEASURE = 'craving', YLAB = '알코올 갈망')
p2 <- plot_bar_compare_mean_TYPE_ver2_KOR(MEASURE = 'concentrate', YLAB = '집중(몰입) 수준')
p3 <- plot_bar_compare_mean_TYPE_ver2_KOR(MEASURE = 'boring', YLAB = '지루함')
p4 <- plot_bar_compare_mean_TYPE_ver2_KOR(MEASURE = 'like_alc', YLAB = '해당 알코올 선호도')
a <- grid.arrange(p1, p2, p3, p4, ncol = 4)

savename <- '4_barplot_compare_mov_img_v2_KOR.png'
ggsave2(file.path(save_path, savename), a, width = 14, height = 4)

# movie vs. image 
p1 <- plot_bar_compare_mean_TYPE(DATA = df_concat, MEASURE = 'craving') #, Y_LOC_group = 8, Y_LOC_each = 6.5)
p2 <- plot_bar_compare_mean_TYPE(DATA = df_concat, MEASURE = 'concentrate') #, Y_LOC_group = 10, Y_LOC_each = 8)
p3 <- plot_bar_compare_mean_TYPE(DATA = df_concat, MEASURE = 'boring')
p4 <- plot_bar_compare_mean_TYPE(DATA = df_concat, MEASURE = 'like_alc')
a <- grid.arrange(p1, p2, p3, p4, ncol = 4)
savename <- '4_barplot_compare_mov_img.png'
ggsave2(file.path(save_path, savename), a, width = 14, height = 4)

# movie vs. image (difference between high-risk and low-risk)
DATA = df_avg
p1 <- plot_barplot_diff(DATA, MEASURE = "craving_mean")
p2 <- plot_barplot_diff(DATA, MEASURE = "concentrate_mean")
p3 <- plot_barplot_diff(DATA, MEASURE = "boring_mean")
p4 <- plot_barplot_diff(DATA, MEASURE = "like_alc_mean")
a <- grid.arrange(p1, p2, p3, p4, ncol = 4)
savename <- "4_barplot_compare_DIFF.png"
ggsave2(file.path(save_path, savename), a, width = 14, height = 4)

# movie (by condition)
MEASURE <- 'craving'
p1 <- plot_bar_compare_mean_COND(DATA <- df_concat_movie, MEASURE = MEASURE, CONDITION = 'social')
p2 <- plot_bar_compare_mean_COND(DATA <- df_concat_movie, MEASURE = MEASURE, CONDITION = 'food')
p3 <- plot_bar_compare_mean_COND(DATA <- df_concat_movie, MEASURE = MEASURE, CONDITION = 'source')
p4 <- plot_bar_compare_mean_COND(DATA <- df_concat_movie, MEASURE = MEASURE, CONDITION = 'sex.x')
p5 <- plot_bar_compare_mean_COND(DATA <- df_concat_movie, MEASURE = MEASURE, CONDITION = 'Alcohol')
a <- grid.arrange(p1, p2, p3, p4, p5, ncol = 3)
savename <- paste0('4_barplot_compare_by_COND_', MEASURE, '.png')
ggsave2(file.path(save_path, savename), a, width = 12, height = 8)

# movie (by condition)
MEASURE <- 'self_ref'
p1 <- plot_bar_compare_mean_COND(DATA <- df_concat_movie, MEASURE = MEASURE, CONDITION = 'social')
p2 <- plot_bar_compare_mean_COND(DATA <- df_concat_movie, MEASURE = MEASURE, CONDITION = 'food')
p3 <- plot_bar_compare_mean_COND(DATA <- df_concat_movie, MEASURE = MEASURE, CONDITION = 'source')
p4 <- plot_bar_compare_mean_COND(DATA <- df_concat_movie, MEASURE = MEASURE, CONDITION = 'sex.x')
p5 <- plot_bar_compare_mean_COND(DATA <- df_concat_movie, MEASURE = MEASURE, CONDITION = 'Alcohol')
a <- grid.arrange(p1, p2, p3, p4, p5, ncol = 3)
savename <- paste0('4_barplot_compare_by_COND_', MEASURE, '.png')
ggsave2(file.path(save_path, savename), a, width = 12, height = 8)



## fig5_scatter plot for each stimuli ##
DATA = df_concat_movie

plot_scatterplot_each_stim(DATA, MEASURE_1 = 'craving', MEASURE_2 = 'AUDIT.K')
plot_scatterplot_each_stim(DATA, MEASURE_1 = 'self_ref', MEASURE_2 = 'AUDIT.K')
plot_scatterplot_each_stim(DATA, MEASURE_1 = 'craving', MEASURE_2 = 'PACS.K')
plot_scatterplot_each_stim(DATA, MEASURE_1 = 'self_ref', MEASURE_2 = 'PACS.K')


## fig6_check order effect #
stim_list <- unique(df_movie %>% pull(stim))
df_order <- df_movie %>% mutate(order = rep(c(1:length(stim_list)), each = 1, length.out =n()))
df_concat_order <- df_order %>% arrange(subjID, type, stim) %>%
  inner_join(stim_info, by = 'stim') %>%
  inner_join(df_survey, by = 'subjID')

DATA = df_concat_order
library(lmerTest)

plot_bar_order(DATA, MEASURE = "craving")
one.way <- aov(craving ~ order, data = DATA)
summary(one.way)
mixed_model <- lmer(craving ~ order + (1 | subjID), data = DATA)
summary(mixed_model)

plot_bar_order(DATA, MEASURE = "self_ref")
one.way <- aov(self_ref ~ order, data = DATA)
summary(one.way)
mixed_model <- lmer(self_ref ~ order + (1 | subjID), data = DATA)
summary(mixed_model)

plot_bar_order(DATA, MEASURE = "boring")
one.way <- aov(boring ~ order, data = DATA)
summary(one.way)
mixed_model <- lmer(boring ~ order + (1 | subjID), data = DATA)
summary(mixed_model)

plot_bar_order(DATA, MEASURE = "concentrate")
one.way <- aov(concentrate ~ order, data = DATA)
summary(one.way)
mixed_model <- lmer(concentrate ~ order + (1 | subjID), data = DATA)
summary(mixed_model)

plot_bar_order(DATA, MEASURE = "reason")
one.way <- aov(reason ~ order, data = DATA)
summary(one.way)
mixed_model <- lmer(reason ~ order + (1 | subjID), data = DATA)
summary(mixed_model)

plot_bar_order(DATA, MEASURE = "like_alc")
one.way <- aov(like_alc ~ order, data = DATA)
summary(one.way)
mixed_model <- lmer(like_alc ~ order + (1 | subjID), data = DATA)
summary(mixed_model)

plot_bar_order(DATA, MEASURE = "seen_before")
one.way <- aov(seen_before ~ order, data = DATA)
summary(one.way)
mixed_model <- lmer(seen_before ~ order + (1 | subjID), data = DATA)
summary(mixed_model)

plot_bar_order(DATA, MEASURE = "like_food")
one.way <- aov(like_food ~ order, data = DATA)
summary(one.way)
mixed_model <- lmer(like_food ~ order + (1 | subjID), data = DATA)
summary(mixed_model)

plot_bar_order(DATA, MEASURE = "typicality")
one.way <- aov(typicality ~ order, data = DATA)
summary(one.way)
mixed_model <- lmer(typicality ~ order + (1 | subjID), data = DATA)
summary(mixed_model)


# regression to check order effect
reg <- lmer(craving ~ order + boring + order*boring + (1|subjID), data = DATA)
summary(reg)

reg <- lmer(craving ~ like_alc + (1|subjID), data = DATA)
summary(reg)

# Check familiarity effect (seen_before)
DATA <- DATA %>% mutate(seen_before = as.factor(seen_before))

one.way <- aov(craving ~ seen_before, data = DATA)
summary(one.way)
mixed_model <- lmer(craving ~ seen_before + (1 | subjID), data = DATA)
summary(mixed_model)

one.way <- aov(self_ref ~ seen_before, data = DATA)
summary(one.way)
mixed_model <- lmer(self_ref ~ seen_before + (1 | subjID), data = DATA)
summary(mixed_model)

one.way <- aov(concentrate ~ seen_before, data = DATA)
summary(one.way)
mixed_model <- lmer(concentrate ~ seen_before + (1 | subjID), data = DATA)
summary(mixed_model)

one.way <- aov(boring ~ seen_before, data = DATA)
summary(one.way)
mixed_model <- lmer(boring ~ seen_before + (1 | subjID), data = DATA)
summary(mixed_model)

one.way <- aov(reason ~ seen_before, data = DATA)
summary(one.way)
mixed_model <- lmer(reason ~ seen_before + (1 | subjID), data = DATA)
summary(mixed_model)

one.way <- aov(typicality ~ seen_before, data = DATA)
summary(one.way)
mixed_model <- lmer(typicality ~ seen_before + (1 | subjID), data = DATA)
summary(mixed_model)



summary_table <- DATA %>%
  group_by(seen_before) %>%
  summarize(mean_craving = mean(craving),
            count = n(),
            mean_se = sd(craving) / sqrt(n()))

summary_table

# check percentage of seen_before per stimulus
summary_table_2 <- DATA %>%
  group_by(stim, seen_before) %>%
  summarize(count = n(), .groups = "drop") %>%
  group_by(stim) %>%
  mutate(percent = count / sum(count) * 100) %>%
  filter(seen_before == 1)
summary(summary_table_2$percent)

# check percentage of seen_before per participant
summary_table_3 <- DATA %>%
  group_by(subjID, seen_before) %>%
  summarize(count = n()) %>%
  filter(seen_before == 3)

summary_table_3 %>%
  group_by(count) %>%
  summarize(n = n()) %>%
  mutate(percent = round(n / sum(n) * 100, 1)) 




p <- ggplot(DATA, aes(x = as.factor(seen_before), y = craving)) + 
  geom_bar(stat = 'summary', fun= 'mean') + 
  scale_x_discrete(labels = c("never seen (1)", "partly seen (2)", "seen all (3)")) + 
  geom_errorbar(stat = "summary", fun.data = "mean_se", width = 0.2)

savename = file.path(save_path, '6_check_familiarity_effect.png')
ggsave2(savename, p, width = 5, height = 4)

# correlation plot between variables 
if (!require("corrplot")) install.packages("corrplot")
library(corrplot)
library(GGally)

cor.mtest <- function(mat, ...) {
  mat <- as.matrix(mat)
  n <- ncol(mat)
  p.mat<- matrix(NA, n, n)
  diag(p.mat) <- 0
  for (i in 1:(n - 1)) {
    for (j in (i + 1):n) {
      tmp <- cor.test(mat[, i], mat[, j], ...)
      p.mat[i, j] <- p.mat[j, i] <- tmp$p.value
    }
  }
  colnames(p.mat) <- rownames(p.mat) <- colnames(mat)
  p.mat
}

measureList = c("craving", "self_ref", "concentrate", "boring", "reason", 
                "typicality","like_alc", "like_food", 
                 "typicality", "order")

labelList <- measureList

dat.ggally <- DATA[, measureList]

M <- cor(dat.ggally)
colnames(M) <- labelList
rownames(M) <- labelList
p.mat <- cor.mtest(dat.ggally) # t test 
colnames(p.mat) <- labelList
rownames(p.mat) <- labelList

file_path = file.path(save_path, '6_correlation_matrix.png')
png(height = 1200, width = 1200, file = file_path, type = 'cairo')
p <- corrplot(M, type="lower", p.mat = p.mat, method = 'color',
              sig.level = 0.05, insig = "blank",
              addCoef.col = 'black',
              tl.col = 'black', tl.srt = 45, tl.cex = 2, # size of the text in the axis
              number.cex = 1.5, number.digits = 1, # size of the coefficients in the axis
              cl.cex = 1.5) # size of the number of color bar

dev.off()




# plot_scatterplot(DATA, MEASURE_1 = "craving", MEASURE_2 = "boring")


### check correlation of order (x really informative)
# MEASURE_1 <- "order"
# MEASURE_2 <- "craving"
# stats <- get_corr_stats(DATA, MEASURE_1, MEASURE_2)
# p <- ggplot(DATA, aes(x=eval(parse(text = MEASURE_1)), y=eval(parse(text = MEASURE_2)))) +
#   geom_point(size=3 ,shape = 19, aes(color = alc_group)) +
#   geom_smooth(method = lm, se = FALSE, color = "black") + 
#   xlab(MEASURE_1) + 
#   ylab(MEASURE_2) + 
#   scale_color_manual(values = c(c_palette[1], c_palette[2])) +
#   theme_classic() + 
#   theme(axis.text= element_text(size = fontsize),
#         axis.title = element_text(size = fontsize* 1.5),
#         legend.position = "None")  
# p



################## AVERAGE ##################### (OLD)
# df_stimuli_movie <- df_movie %>%
#   group_by(stim) %>%
#   summarize(craving_mean = mean(craving),
#             craving_sd = sd(craving),
#             self_ref_mean = mean(self_ref),
#             self_ref_sd = sd(self_ref),
#             concentrate_mean = mean(concentrate),
#             boring_mean = mean(boring),
#             reason_mean = mean(reason),
#             typicality_mean = mean(typicality),
#             like_alc_mean = mean(like_alc),
#             like_food_mean = mean(like_food)
#   ) %>%
#   inner_join(stim_info, by = 'stim') %>%
#   mutate(food = as.factor(food),
#          stim = as.factor(stim))
# 
# 
# df_stimuli_image <- df_image %>% 
#   group_by(stim) %>%
#   summarize(craving_mean = mean(craving), 
#             craving_sd = sd(craving),
#             concentrate_mean = mean(concentrate),
#             boring_mean = mean(boring),
#             like_alc_mean = mean(like_alc)
#   ) %>% 
#   inner_join(stim_info, by = 'stim') %>%
#   mutate(stim = as.factor(stim))

# df_concat_movie %>% 
#   group_by(stim) %>%
#   summarize(craving_mean = mean(craving),
#             craving_sd = sd(craving),
#             self_ref_mean = mean(self_ref),
#             self_ref_sd = sd(self_ref),
#             concentrate_mean = mean(concentrate),
#             boring_mean = mean(boring),
#             reason_mean = mean(reason),
#             typicality_mean = mean(typicality),
#             like_alc_mean = mean(like_alc),
#             like_food_mean = mean(like_food)
#   ) %>%
#   inner_join(stim_info, by = 'stim') %>%
#   mutate(food = as.factor(food),
#          stim = as.factor(stim))



## compare (movie vs. image) - whole stimuli 
# plot_bar_compare_all(DATA_MOVIE = df_stimuli_movie, DATA_IMAGE = df_stimuli_image, MEASURE = 'craving_mean', Y_MIN = -5, Y_MAX = 7) 
# plot_bar_compare_all(DATA_MOVIE = df_stimuli_movie, DATA_IMAGE = df_stimuli_image, MEASURE = 'concentrate_mean', Y_MIN =0, Y_MAX = 10)
# plot_bar_compare_all(DATA_MOVIE = df_stimuli_movie, DATA_IMAGE = df_stimuli_image, MEASURE = 'boring_mean', Y_MIN = 0, Y_MAX = 7)
# plot_bar_compare_all(DATA_MOVIE = df_stimuli_movie, DATA_IMAGE = df_stimuli_image, MEASURE = 'like_alc_mean', Y_MIN = 0, Y_MAX = 10)

# bar_graph_basic(DATA = df_stimuli_movie, MEASURE = 'self_ref_mean')
# bar_graph_basic(DATA = df_stimuli_movie, MEASURE = 'concentrate_mean')
# bar_graph_basic(DATA = df_stimuli_movie, MEASURE = 'boring_mean')



bar_graph_by_condition(DATA = DATA, MEASURE = 'craving_mean', CONDITION = 'social')
bar_graph_by_condition(DATA = DATA, MEASURE = 'craving_mean', CONDITION = 'sex')

bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'craving_mean', CONDITION = 'sex')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'craving_mean', CONDITION = 'Alcohol')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'craving_mean', CONDITION = 'food')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'craving_mean', CONDITION = 'source')

bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'self_ref_mean', CONDITION = 'social')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'self_ref_mean', CONDITION = 'sex')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'self_ref_mean', CONDITION = 'Alcohol')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'self_ref_mean', CONDITION = 'food')

bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'like_alc_mean', CONDITION = 'social')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'like_alc_mean', CONDITION = 'sex')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'like_alc_mean', CONDITION = 'Alcohol')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'like_alc_mean', CONDITION = 'food')

bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'like_food_mean', CONDITION = 'social')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'like_food_mean', CONDITION = 'sex')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'like_food_mean', CONDITION = 'Alcohol')
bar_graph_by_condition(DATA = df_stimuli_movie, MEASURE = 'like_food_mean', CONDITION = 'food')
