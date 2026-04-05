# Codes to check behavioral data & survey data [Project_alcohol_dtx - watching]
# by Mina Kwon (Jan, 2024) 

###### Set path & read data ######
rm(list = ls())
library(stringr)

# local 
# current_dir = getwd()
# if (str_ends(current_dir, '0_behav_data_preprocess') == FALSE){
#   if (str_ends(current_dir, 'Movie_watching') == TRUE){
#     setwd(file.path(getwd(), 'analysis_mri/0_behav_data_preprocess/'))   
#   }
#   if (str_ends(current_dir, 'analysis_mri') == TRUE){
#     setwd(file.path(getwd(), '0_behav_data_preprocess/'))   
#   }
# }
# server 
setwd('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/0_behav_data_preprocess/')

# Get the behavioral data (created using '2_DTx_movie_all_behav_data.R')
source('2_DTx_movie_all_behav_data.R')
df_concat_survey_old <- df_concat_survey
processed_data_path <- './processed_data/'
df_concat_survey_with_pca <- file.path(processed_data_path, 'df_concat_survey_pca_N61.csv')
df_concat_survey <- read.csv(df_concat_survey_with_pca)

# Get the function! 
source('DTx_movie_analysis_functions.R')

# save_path 
subj_list <- unique(df_concat_survey$subjID)
# save_path <- sprintf('./figures_n%i_%s/', length(subj_list), alc_crit)
save_path <- './figures/'

if (!file.exists(save_path)) {
  # If not, create the folder
  dir.create(save_path)
  print(paste("Folder created:", save_path))
} else{
  print('Folder already exists')
}

#### Check distribution of pc1 ####
PCA_NAME = 'PC1_AUD'

p <- ggplot(df_concat_survey, aes(x = PC1_AUD)) +
  geom_histogram(binwidth = 1, fill = "skyblue", color = "black") +
  labs(title = sprintf("Histogram of %s", PCA_NAME), x = "PC1 (addiction severity)", y = "Frequency")
savename <- file.path(save_path, sprintf('5_%s_distribution_n%i.png', PCA_NAME, length(subj_list)))
ggsave2(savename, plot = p, width = 6, height = 5)

#### Check with individual scatterplot ####
DATA <- df_concat_survey
MEASURE_2 <- "PC1_AUD"
YLAB <- "alcohol addiction severity"

MEASURE_1 <- "age"
plot_scatterplot_PCA(DATA, MEASURE_1, MEASURE_2, XLAB = MEASURE_1, YLAB)

MEASURE_1 <- "STAI.S"
plot_scatterplot_PCA(DATA, MEASURE_1, MEASURE_2, XLAB = MEASURE_1, YLAB)

MEASURE_1 <- "STAI.T"
plot_scatterplot_PCA(DATA, MEASURE_1, MEASURE_2, XLAB = MEASURE_1, YLAB)

MEASURE_1 <- "BIS"
plot_scatterplot_PCA(DATA, MEASURE_1, MEASURE_2, XLAB = MEASURE_1, YLAB)

MEASURE_1 <- "BIS_nonplanning"
plot_scatterplot_PCA(DATA, MEASURE_1, MEASURE_2, XLAB = MEASURE_1, YLAB)

MEASURE_1 <- "IQ"
plot_scatterplot_PCA(DATA, MEASURE_1, MEASURE_2, XLAB = MEASURE_1, YLAB)

MEASURE_1 <- "WMI"
plot_scatterplot_PCA(DATA, MEASURE_1, MEASURE_2, XLAB = MEASURE_1, YLAB)

MEASURE_1 <- "BDI"
plot_scatterplot_PCA(DATA, MEASURE_1, MEASURE_2, XLAB = MEASURE_1, YLAB)

MEASURE_1 <- "BAI"
plot_scatterplot_PCA(DATA, MEASURE_1, MEASURE_2, XLAB = MEASURE_1, YLAB)

# JUST Compute ALL at once!!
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

# ALL 
measureList = c("PC1_AUD", "DSM.5_score", "AUDIT1", "AUDIT.K", "PACS.K", "alcohol_freq",
                "SOCRATES_recognition", "SOCRATES_ambivalence", "SOCRATES_taking_steps", 
                "RCQ_precontemplation","RCQ_contemplation", "RCQ_action", 
                'DMQ_social', 'DMQ_coping', 'DMQ_enhancement', 'DMQ_conformity',
                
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

file_path = file.path(save_path, sprintf('5_%s_correlation_matrix_n%d.png', PCA_NAME, nrow(df_concat_survey)))
png(height = 1500, width = 1500, file = file_path, type = 'cairo')
p <- corrplot(M, type="lower", p.mat = p.mat, method = 'color',
              sig.level = 0.05, insig = "blank",
              addCoef.col = 'black',
              tl.col = 'black', tl.srt = 45, tl.cex = 2, # size of the text in the axis
              number.cex = 1.5, number.digits = 1, # size of the coefficients in the axis
              cl.cex = 1.5) # size of the number of color bar

dev.off()


# addiction
DATA <- df_concat_survey
measureList = c("PC1_AUD", "DSM.5_score", "AUDIT1", "AUDIT.K", "PACS.K", "alcohol_freq",
                "SOCRATES_recognition", "SOCRATES_ambivalence", "SOCRATES_taking_steps", 
                "RCQ_precontemplation","RCQ_contemplation", "RCQ_action", 
                'DMQ_social', 'DMQ_coping', 'DMQ_enhancement', 'DMQ_conformity') 

labelList <- measureList

dat.ggally <- DATA[, measureList]

M <- cor(dat.ggally)
colnames(M) <- labelList
rownames(M) <- labelList
p.mat <- cor.mtest(dat.ggally) # t test 
colnames(p.mat) <- labelList
rownames(p.mat) <- labelList

file_path = file.path(save_path, sprintf('5_%s_correlation_matrix_n%d_addiction.png', PCA_NAME,nrow(df_concat_survey)))
png(height = 1500, width = 1500, file = file_path, type = 'cairo')
p <- corrplot(M, type="lower", p.mat = p.mat, method = 'color',
              sig.level = 0.05, insig = "blank",
              addCoef.col = 'black',
              tl.col = 'black', tl.srt = 45, tl.cex = 2, # size of the text in the axis
              number.cex = 1.5, number.digits = 1, # size of the coefficients in the axis
              cl.cex = 1.5) # size of the number of color bar

dev.off()

# Others
measureList = c("PC1_AUD",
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

file_path = file.path(save_path, sprintf('5_%s_correlation_matrix_n%d_others.png', PCA_NAME, nrow(df_concat_survey)))
png(height = 1500, width = 1500, file = file_path, type = 'cairo')
p <- corrplot(M, type="lower", p.mat = p.mat, method = 'color',
              sig.level = 0.05, insig = "blank",
              addCoef.col = 'black',
              tl.col = 'black', tl.srt = 45, tl.cex = 2, # size of the text in the axis
              number.cex = 1.5, number.digits = 1, # size of the coefficients in the axis
              cl.cex = 1.5) # size of the number of color bar

dev.off()

