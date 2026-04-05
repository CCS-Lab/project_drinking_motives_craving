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
save_dir <- './figures/'

if (!file.exists(save_dir)) {
  # If not, create the folder
  dir.create(save_dir)
  print(paste("Folder created:", save_dir))
} else{
  print('Folder already exists')
}

########################################################################
############## fig0_Check data (histogram, count N) ####################
########################################################################
###### Check distribution #####
library(Cairo)


# DSM-5
save_path <- file.path(save_dir, sprintf('0_histogram_DSM5_n%d_mild.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- plot_histogram(DATA = df_concat_survey, MEASURE = 'DSM.5_score', BINWIDTH = 1, CUTOFF = 2) + 
  annotate("text", x = 4, y = 11, label = sprintf("cutoff=2"), color = "red", size = 7) +
  scale_x_continuous(breaks = seq(0, 11), 'DSM.5_score')
print(p)
dev.off()

# p
# ggsave2(save_path, width = 5, height=5)

# DSM-5 (v2)
save_path = file.path(save_dir, sprintf('0_histogram_DSM5_n%d_moderate.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- plot_histogram(DATA = df_concat_survey, MEASURE = 'DSM.5_score', BINWIDTH = 1, CUTOFF = 4) + 
  annotate("text", x = 6, y = 10, label = sprintf("cutoff=4"), color = "red", size = 7) +
  scale_x_continuous(breaks = seq(0, 11), 'DSM.5_score')
print(p)
dev.off()


### update data to exclude outliers! ### 
# df_concat_survey <- df_concat_survey %>% filter(!subjID %in% outlier_list)

# PACS-K
save_path = file.path(save_dir, sprintf('0_histogram_PACS_n%d.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- plot_histogram(DATA = df_concat_survey, MEASURE = 'PACS.K', CUTOFF = mean(df_concat_survey$PACS.K)) + 
  annotate("text", x = 20, y = 15, label = sprintf("mean=%.2f\n(sd = %.2f)", round(mean(df_concat_survey$PACS.K),2), round(sd(df_concat_survey$PACS.K),2)), color = "red", size = 7)
print(p)
dev.off()

# Age
save_path = file.path(save_dir, sprintf('0_histogram_age_n%d.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <-plot_histogram(DATA = df_concat_survey, MEASURE = 'age', CUTOFF = mean(df_concat_survey$age)) + 
  annotate("text", x = 50, y = 14, label = sprintf("mean=%.2f\n(sd = %.2f)", round(mean(df_concat_survey$age),2), round(sd(df_concat_survey$age),2)), color = "red", size = 7)
print(p)
dev.off()

summary(df_concat_survey$age)
# AUDIT-K
save_path = file.path(save_dir, sprintf('0_histogram_AUDIT_visit1_n%d.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- plot_histogram(DATA = df_concat_survey, MEASURE = 'AUDIT1', CUTOFF = mean(df_concat_survey$AUDIT1)) + 
  annotate("text", x = 27, y = 15, label = sprintf("mean=%.2f\n(sd = %.2f)", round(mean(df_concat_survey$AUDIT1),2), round(sd(df_concat_survey$AUDIT1),2)), color = "red", size = 7) + 
  xlab('AUDIT (visit 1)')
print(p)
dev.off()


# AUDIT - visit 2
save_path = file.path(save_dir, sprintf('0_histogram_AUDIT_visit2_n%d.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <-plot_histogram(DATA = df_concat_survey, MEASURE = 'AUDIT.K', CUTOFF = mean(df_concat_survey$AUDIT.K)) + 
  annotate("text", x = 26, y = 15, label = sprintf("mean=%.2f\n(sd = %.2f)", round(mean(df_concat_survey$AUDIT.K),2), round(sd(df_concat_survey$AUDIT.K),2)), color = "red", size = 7) + 
  xlab('AUDIT (visit 2)')
print(p)
dev.off()




# surveys: AUDIT1, BDI, BAI, BIS, SOCRATES, PSQI
# test: VCI,PRI,WMI,PSI, IQ
# info: sex, gender, age, brithdate, marriage, education, job, job_pre, economic, psych_diagnosis

# BDI
# Total score of 0–13 is considered minimal range, 14–19 is mild, 20–28 is moderate, and 29–63 is severe.
save_path = file.path(save_dir, sprintf('0_histogram_BDI_n%d.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- plot_histogram(DATA = df_concat_survey, MEASURE = 'BDI', BINWIDTH = 3) + 
  geom_vline(aes(xintercept = 14), color = "blue", linetype = "dashed", size = 1) + 
  geom_vline(aes(xintercept = 20), color = "brown", linetype = "dashed", size = 1) + 
  geom_vline(aes(xintercept = 28), color = "red", linetype = "dashed", size = 1) + 
  annotate("text", x = 14 + 14, y = 5, label = sprintf('>= 14: mild (n=%d)', nrow(df_concat_survey %>% filter(BDI >= 14 & BDI < 20))), color = "blue", size = 4) + 
  annotate("text", x = 20 + 11.7, y = 6, label = sprintf('>= 20: moderate (n=%d)', nrow(df_concat_survey %>% filter(BDI >= 20 & BDI < 29))), color = "brown", size = 4) + 
  annotate("text", x = 29 + 14, y = 7, label = sprintf('>= 29: severe (n=%d)', nrow(df_concat_survey %>% filter(BDI >= 29))), color = "red", size = 4) + 
  xlim(c(-1,63))
print(p)
dev.off()



# Print the rows with missing values
rows_with_missing <- !complete.cases(df_concat_survey$BDI)
print(df_concat_survey[rows_with_missing, ])

# BIS
save_path = file.path(save_dir, sprintf('0_histogram_BIS_n%d.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <-plot_histogram(DATA = df_concat_survey, MEASURE = 'BIS', CUTOFF = mean(df_concat_survey$BIS)) + 
  annotate("text", x = 125, y = 10, label = sprintf("mean=%.2f\n(sd = %.2f)", round(mean(df_concat_survey$BIS),2), round(sd(df_concat_survey$BIS),2)), color = "red", size = 7)
print(p)
dev.off()



# BAI
save_path = file.path(save_dir, sprintf('0_histogram_BAI_n%d.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- plot_histogram(DATA = df_concat_survey, MEASURE = 'BAI', CUTOFF =mean(df_concat_survey$BAI)) + 
  annotate("text", x = 15, y = 15, label = sprintf("mean=%.2f\n(sd = %.2f)", round(mean(df_concat_survey$BAI),2), round(sd(df_concat_survey$BAI),2)), color = "red", size = 7)
print(p)
dev.off()


# PSQI
# plot_histogram(DATA = df_concat_survey, MEASURE = 'PSQI', BINWIDTH = 1, CUTOFF = 5) + 
#   annotate("text", x = 8, y = 7, label = sprintf("cutoff=5\n(n=%d)", nrow(df_concat_survey %>% filter(PSQI >= 5))), color = "red", size = 7)
# ggsave2(file.path(save_path, sprintf('0_histogram_PSQI_n%d.png', nrow(df_concat_survey))), width = 5, height=5)

# RCQ (categorical value )
data_for_hist <- data.frame(RCQ_stage = df_concat_survey$RCQ_stage)
category_counts <- data_for_hist %>%
  group_by(RCQ_stage) %>%
  summarize(Frequency = n())
save_path = file.path(save_dir, sprintf('0_histogram_RCQ_n%d.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 600, height = 400)
p <- ggplot(category_counts, aes(x = RCQ_stage, y = Frequency)) +
  geom_bar(stat = "identity", fill = "#999999") +
  labs(y = "Frequency") +
  theme_minimal()+ 
  theme(axis.text= element_text(size = fontsize),
        axis.title = element_text(size = fontsize * 1.5),
        legend.position = "none")
print(p)
dev.off()



# DSM-5 (categorical value )
data_for_hist <- data.frame(DSM_group = df_concat_survey$alc_group_dsm5)
data_for_hist$DSM_group <- factor(data_for_hist$DSM_group, levels = c("non", "mild", "moderate", "severe"))
category_counts <- data_for_hist %>%
  group_by(DSM_group) %>%
  summarize(Frequency = n())
save_path = file.path(save_dir, sprintf('0_histogram_DSM5_n%d.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 600, height = 400)
p <- ggplot(category_counts, aes(x = DSM_group, y = Frequency)) +
  geom_bar(stat = "identity", fill = "#999999") +
  labs(y = "Number of participants") +
  xlab('DSM5 AUD diagnosis') + 
  theme_minimal() + 
  theme(
    axis.text = element_text(size = fontsize),
    axis.title = element_text(size = fontsize * 1.5),
    legend.position = "none",
    panel.grid = element_blank(),  # Remove grid lines
    panel.border = element_blank(), # Remove all borders
    axis.line = element_line(linewidth = 0.5)  # Add axis lines
  ) +
  theme(axis.line.y = element_line(color = "black"),  # Add left border
        axis.line.x = element_line(color = "black"))  # Add bottom border
print(p)
dev.off()



# IQ
save_path = file.path(save_dir, sprintf('0_histogram_IQ_n%d.png', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- plot_histogram(DATA = df_concat_survey, MEASURE = 'IQ', BINWIDTH = 4, CUTOFF = mean(df_concat_survey$IQ)) + 
  annotate("text", x = 100, y = 9, label = sprintf("mean=%.2f\n(sd = %.2f)", round(mean(df_concat_survey$IQ),2), round(sd(df_concat_survey$IQ),2)), color = "red", size = 7) + 
  xlim(70, 150) + ylim(0, 10)
print(p)
dev.off()

# Print the rows with missing values
rows_with_missing <- !complete.cases(df_concat_survey$IQ)
print(df_concat_survey[rows_with_missing, ])

###### group-wise bar graph #####
# DSM-5
save_path = file.path(save_dir, sprintf('0_count_DSM_moderate_n%d.pdf', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- df_concat_survey %>% dplyr::select(alc_group_dsm5_moderate) %>% group_by(alc_group_dsm5_moderate) %>% count() %>%
  ggplot(aes(x=alc_group_dsm5_moderate, y = n, fill = alc_group_dsm5_moderate)) +
  geom_col(aes(fill = alc_group_dsm5_moderate), width = 0.7) +
  scale_fill_manual(values = c(c_palette[1], c_palette[2])) +
  geom_text(aes(label = paste('n = ', n, sep='')), vjust = 1.5, colour = "white", size = 8, fontface = "italic") +
  theme_classic() +
  theme(axis.text= element_text(size = fontsize),
        axis.title = element_text(size = 0),
        legend.position = "none")
print(p)
dev.off()


save_path = file.path(save_dir, sprintf('0_count_DSM_severe_n%d.pdf', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- df_concat_survey %>% dplyr::select(alc_group_dsm5_severe) %>% group_by(alc_group_dsm5_severe) %>% count() %>%
  ggplot(aes(x=alc_group_dsm5_severe, y = n, fill = alc_group_dsm5_severe)) +
  geom_col(aes(fill = alc_group_dsm5_severe), width = 0.7) +
  scale_fill_manual(values = c(c_palette[1], c_palette[2])) +
  geom_text(aes(label = paste('n = ', n, sep='')), vjust = 1.5, colour = "white", size = 8, fontface = "italic") +
  theme_classic() +
  theme(axis.text= element_text(size = fontsize),
        axis.title = element_text(size = 0),
        legend.position = "none")
print(p)
dev.off()




# AUDIT-K (visit 2) 
save_path = file.path(save_dir, sprintf('0_count_AUDIT_visit2_n%d.pdf', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- df_concat_survey %>% dplyr::select(alc_group_audit) %>% group_by(alc_group_audit) %>% count() %>%
  ggplot(aes(x=alc_group_audit, y = n, fill = alc_group_audit)) +
  geom_col(aes(fill = alc_group_audit), width = 0.7) +
  scale_fill_manual(values = c(c_palette[1], c_palette[2])) +
  geom_text(aes(label = paste('n = ', n, sep='')), vjust = 1.5, colour = "white", size = 8, fontface = "italic") +
  theme_classic() +
  theme(axis.text= element_text(size = fontsize),
        axis.title = element_text(size = 0),
        legend.position = "none")
print(p)
dev.off()


# AUDIT1 (visit 1)
save_path = file.path(save_dir, sprintf('0_count_AUDIT_visit1_n%d.pdf', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- df_concat_survey %>% dplyr::select(alc_group_audit_visit1) %>% group_by(alc_group_audit_visit1) %>% count() %>%
  ggplot(aes(x=alc_group_audit_visit1, y = n, fill = alc_group_audit_visit1)) +
  geom_col(aes(fill = alc_group_audit_visit1), width = 0.7) +
  scale_fill_manual(values = c(c_palette[1], c_palette[2])) +
  geom_text(aes(label = paste('n = ', n, sep='')), vjust = 1.5, colour = "white", size = 8, fontface = "italic") +
  theme_classic() +
  theme(axis.text= element_text(size = fontsize),
        axis.title = element_text(size = 0),
        legend.position = "none")
print(p)
dev.off()

# sex (0: male / 1: female)
save_path = file.path(save_dir, sprintf('0_count_sex_n%d.pdf', nrow(df_concat_survey)))
CairoPNG(filename = save_path, width = 400, height = 400)
p <- df_concat_survey %>% dplyr::select(sex) %>% group_by(sex) %>% count() %>% mutate(sex = ifelse(sex == 1, 'female', ifelse(sex == 0, 'male', NA))) %>%
  ggplot(aes(x=sex, y = n), fill = 'grey') +
  geom_col( width = 0.7) +
  geom_text(aes(label = paste('n = ', n, sep='')), vjust = 1.5, colour = "white", size = 8, fontface = "italic") +
  theme_classic() +
  theme(axis.text= element_text(size = fontsize),
        axis.title = element_text(size = 0),
        legend.position = "none")
print(p)
dev.off()



########################################################################
########### fig1_Check group-wise mean of variables (+ t.test) #########
########################################################################
# Update dataframe so that alc_group <- alc_group_audit
alc_crit <- 'AUDIT'
df_concat_survey <- df_concat_survey %>% mutate(alc_group = alc_group_audit)

p0 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'AUDIT.K')
p1 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'PACS.K')
p2 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'DSM.5_score')
a <- grid.arrange(p0, p1, p2, ncol = 3)
ggsave(file.path(save_dir, sprintf('1_compare_addiction_%s_n%d_%s.pdf', 'ALL', nrow(df_concat_survey), alc_crit)), a, width = 20, height=5, device = "pdf")


p0 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'age')
p1 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'IQ')
p2 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'BDI')
p3 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'BAI')
p4 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'STAI.S')
p5 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'STAI.T')
p6 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'BIS')
# p7 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'PSQI')

a <- grid.arrange(p0, p1, p2, p3, p4, p5, p6,ncol = 4)
ggsave(file.path(save_dir, sprintf('1_compare_covariates_%s_n%d_%s.pdf', 'ALL', nrow(df_concat_survey), alc_crit)), a, width = 20, height=10, device = "pdf")
  
# Update dataframe so that alc_group <- alc_group_dsm5
# mild 
alc_crit <- 'DSM5'
df_concat_survey <- df_concat_survey %>% mutate(alc_group = alc_group_dsm5_mild)

p0 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'AUDIT.K')
p1 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'PACS.K')
p2 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'DSM.5_score')
a <- grid.arrange(p0, p1, p2, ncol = 4)
ggsave(file.path(save_dir, sprintf('1_compare_addiction_%s_mild_n%d_%s.pdf', 'ALL', nrow(df_concat_survey), alc_crit)), a, width = 20, height=5, device = "pdf")


p0 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'age')
p1 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'IQ')
p2 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'BDI')
p3 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'BAI')
p4 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'STAI.S')
p5 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'STAI.T')
p6 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'BIS')
# p7 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'PSQI')

a <- grid.arrange(p0, p1, p2, p3, p4, p5, p6, ncol = 4)
ggsave(file.path(save_dir, sprintf('1_compare_covariates_%s_mild_n%d_%s.pdf', 'ALL', nrow(df_concat_survey), alc_crit)), a, width = 20, height=10, device = "pdf")


# moderate
alc_crit <- 'DSM5'
df_concat_survey <- df_concat_survey %>% mutate(alc_group = alc_group_dsm5_moderate)

p0 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'AUDIT.K')
p1 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'PACS.K')
p2 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'DSM.5_score')
a <- grid.arrange(p0, p1, p2, ncol = 4)
ggsave(file.path(save_dir, sprintf('1_compare_addiction_%s_moderate_n%d_%s.pdf', 'ALL', nrow(df_concat_survey), alc_crit)), a, width = 20, height=5, device = "pdf")


p0 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'age')
p1 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'IQ')
p2 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'BDI')
p3 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'BAI')
p4 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'STAI.S')
p5 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'STAI.T')
p6 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'BIS')
# p7 <- plot_barplot_by_group(DATA = df_concat_survey, MEASURE = 'PSQI')

a <- grid.arrange(p0, p1, p2, p3, p4, p5, p6, ncol = 4)
ggsave(file.path(save_dir, sprintf('1_compare_covariates_%s_moderate_n%d_%s.pdf', 'ALL', nrow(df_concat_survey), alc_crit)), a, width = 20, height=10, device = "pdf")


########################################################################
################# fig2_Check correlation across variables ##############
########################################################################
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

DATA <- df_concat_survey

measureList = c("DSM.5_score", "AUDIT1", "AUDIT.K", "PACS.K", "alcohol_freq",
                "SOCRATES_recognition", "SOCRATES_ambivalence", "SOCRATES_taking_steps", 
                "RCQ_precontemplation","RCQ_contemplation", "RCQ_action", 
                "DMQ_social", "DMQ_conformity", "DMQ_enhancement", "DMQ_coping", 

                "age", "education", "economic", "IQ", "VCI", "PRI","WMI", "PSI", 
                "physical_activities", #"PSQI", 
                
                "BDI", "BAI", "STAI.S", "STAI.T", "BIS", "BIS_cognitive", "BIS_motor", "BIS_nonplanning")

labelList <- measureList

dat.ggally <- DATA[, measureList]

M <- cor(dat.ggally)
colnames(M) <- labelList
rownames(M) <- labelList
p.mat <- cor.mtest(dat.ggally) # t test 
colnames(p.mat) <- labelList
rownames(p.mat) <- labelList

file_path = file.path(save_dir, sprintf('2_correlation_matrix_n%d.png', nrow(df_concat_survey)))
CairoPNG(height = 1500, width = 1500, filename = file_path)
p <- corrplot(M, type="lower", p.mat = p.mat, method = 'color',
         sig.level = 0.05, insig = "blank",
         addCoef.col = 'black',
         tl.col = 'black', tl.srt = 45, tl.cex = 2, # size of the text in the axis
         number.cex = 1.5, number.digits = 1, # size of the coefficients in the axis
         cl.cex = 1.5) # size of the number of color bar

dev.off()






#######################################################################
################## CF) Checking unreliability of AUDIT-K ##############
#######################################################################

# compare AUDIT score in visit1 & visit2
df_long <- gather(df_concat_survey %>% 
                    rename(AUDIT_visit1 = AUDIT1, 
                           AUDIT_visit2 = AUDIT.K) %>%
                    select(subjID, AUDIT_visit1, AUDIT_visit2), 
                  key = "Visit", value = "Value", AUDIT_visit1, AUDIT_visit2)

library(ggrepel)
p <- ggplot(df_long, aes(x = Visit, y = Value, group = subjID, color = subjID, label = subjID)) +
  geom_line() +
  geom_point(size = 3) +
  geom_text_repel(hjust = 1.1, nudge_y = 0.2) +
  labs(x = 'Visit', y = 'Value') +
  scale_color_manual(values = rainbow(length(unique(df_long$subjID))) ) +
  theme_minimal()
p
ggsave2(file.path(save_path, sprintf('0_compare_AUDIT_n%d.png', nrow(df_concat_survey))), width = 5, height=5)

# Exclude outlier (SD > 3)
df_diff_audit <- df_concat_survey %>% 
  mutate(AUDIT_diff = AUDIT1 - AUDIT.K) %>% 
  select(subjID, AUDIT_diff)
audit_ <- df_diff_audit %>% summarise(mean = mean(AUDIT_diff), sd = sd(AUDIT_diff))
audit_sd <- audit_%>% pull(sd)
audit_mean <- audit_%>% pull(mean)
audit_outlier_th <- audit_mean + audit_sd *3

audit_subj_list <- df_diff_audit %>% filter(abs(AUDIT_diff) < audit_outlier_th) %>% pull(subjID)
print(sprintf("outlier with 3 SD: from n=%i to n=%i",
              nrow(df_diff_audit), 
              nrow(df_diff_audit %>% filter(abs(AUDIT_diff) < audit_outlier_th))))
print(paste('excluded:', setdiff(df_diff_audit%>%pull(subjID), audit_subj_list)))

outlier_list <- append(outlier_list, setdiff(df_diff_audit%>%pull(subjID), audit_subj_list))
outlier_list <- unique(outlier_list)
save(outlier_list, file = "./processed_data/behav_outlier_list.RData")
write.csv(outlier_list, file = "./processed_data/behav_outlier_list.csv", row.names = FALSE)


# Plot it only if there is a difference (SD > 3), calculate SD again after that weird subject. 
df_diff_audit <- df_concat_survey %>% filter(!subjID %in% outlier_list) %>% 
  mutate(AUDIT_diff = AUDIT1 - AUDIT.K) %>% 
  select(subjID, AUDIT_diff)
audit_ <- df_diff_audit %>% summarise(mean = mean(AUDIT_diff), sd = sd(AUDIT_diff))
audit_sd <- audit_%>% pull(sd)
audit_mean <- audit_%>% pull(mean)

audit_check_subj <- df_diff_audit %>% filter(abs(AUDIT_diff) > audit_mean + audit_sd) %>% pull(subjID)

p <- ggplot(df_long %>% filter(subjID %in% audit_check_subj)
            , aes(x = Visit, y = Value, group = subjID, color = subjID, label = subjID)) +
  geom_line() +
  geom_point(size = 3) +
  geom_text_repel(hjust = 1.1, nudge_y = 0.2) +
  labs(x = 'Visit', y = 'Value') +
  ggtitle(sprintf("abs(difference) > mean + SD \n mean=%f, sd=%f", audit_mean, audit_sd)) +
  scale_color_manual(values = rainbow(length(unique(df_long$subjID))) ) +
  theme_minimal()
ggsave2(file.path(save_path, sprintf('0_compare_AUDIT_n%d_CHECK.png', nrow(df_concat_survey))), width = 5, height=5)
