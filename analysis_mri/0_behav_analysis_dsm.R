###### Set path & read data ######
rm(list = ls())

# local 
setwd("/Users/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/")
# server 
# setwd('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/')

# Get the behavioral data (created using '2_DTx_movie_all_behav_data.R')
source('./0_behav_data_preprocess/2_DTx_movie_all_behav_data.R')
df_all_old <- df_all
setwd("/Users/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/")
# setwd('/home/minakwon/github_repo/project_alcohol_dtx_movie/analysis_mri/')
source('0_behav_functions.R')

processed_data_path <- './0_behav_data_preprocess/processed_data/'
df_all_with_pca <- file.path(processed_data_path, 'df_all_pca_N61_filtered_sleep.csv')


# df_all_with_pca <- file.path(processed_data_path, 'df_all_pca_N58_filtered_sleep_motion.csv')
df_all <- read.csv(df_all_with_pca)

df_all <- df_all %>% mutate(craving_self = craving * self_ref)

# Update data to exclude outliers 
# load(file.path(processed_data_path, 'behav_outlier_list.RData'))
# df_all           <- df_all %>% filter(!subjID %in% outlier_list)
# df_concat_survey <- df_concat_survey %>% filter(!subjID %in% outlier_list)
# df_concat_visit2 <- df_concat_visit2 %>% filter(!subjID %in% outlier_list)
# df_movie         <- df_movie %>% filter(!subjID %in% outlier_list)

# Update dataframe so that alc_group <- alc_group_audit
alc_crit <- 'DSM.5_score'
# df_all <- df_all %>% mutate(alc_group = alc_group_audit)

# save_path 
subj_list <- unique(df_all$subjID)
save_path <- './figures/'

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
df_mean <- df_all %>% dplyr::select(subjID, craving, self_ref, craving_self, DSM.5_score) %>% 
  group_by(subjID, DSM.5_score) %>% 
  summarise(mean_craving = mean(craving), 
            mean_self_ref = mean(self_ref),
            mean_craving_self = mean(craving_self)
            ) %>%
  ungroup() %>%
  mutate(subjID = as.character(subjID),
         DSM.5_score = as.numeric(DSM.5_score))



# figure => 2_scatter_PC1_all_mean_craving_n30.pdf
# Create a new column for color based on DSM.5_score
DATA <- df_mean

dsm_cutoff = 4 # moderate AUD~ 
DATA_v2 <- DATA %>%
  mutate(color_group = ifelse(DSM.5_score < dsm_cutoff, 'low', 'high'))



MEASURE_1 <- alc_crit
MEASURE_2 <- 'mean_craving'
plot_scatterplot(DATA, MEASURE_1, MEASURE_2, XLAB = 'alcohol addiction severity', YLAB = 'mean craving')

MEASURE_1 <- alc_crit
MEASURE_2 <- 'mean_self_ref'
plot_scatterplot(DATA, MEASURE_1, MEASURE_2, XLAB = 'alcohol addiction severity', YLAB = 'mean self-relatedness')

MEASURE_1 <- alc_crit
MEASURE_2 <- 'mean_craving_self'
plot_scatterplot(DATA, MEASURE_1, MEASURE_2, XLAB = 'alcohol addiction severity', YLAB = 'mean craving x self')


################################################################################
################################### Mediation model ############################
################################################################################
DATA <- df_mean

X_colname <- 'DSM.5_score'
Y_colname <- 'mean_craving'
M_colname <- 'mean_self_ref'
rlt <- run_mediation_analysis(DATA, X_colname, Y_colname, M_colname, save_path = save_path)



################################################################################
########################### Linear mixed effects modeling ######################
################################################################################
DATA = df_all
MEASURE_1 = 'self_ref'
MEASURE_2 = 'craving'
XLAB = 'self-relatedness'
YLAB = 'craving'
savename <- sprintf("1_linegraph_%s_%s_n%i.png", MEASURE_1, MEASURE_2, length(subj_list))
draw_linear_mixed_effects(DATA, MEASURE_1, MEASURE_2, XLAB, YLAB, savename)
run_mixed_effects_model(DATA = df_all, 'DSM.5_score')

################################################################################
ADDICTION_MEASURE = 'DSM.5_score'

DATA_tmp <- DATA %>% 
  mutate(addiction_severity = eval(parse(text=ADDICTION_MEASURE))) %>%
  select(subjID, craving, self_ref, addiction_severity, stim)

# df_scaled <- DATA_tmp %>%
#   group_by(subjID) %>%
#   mutate(craving = scale(craving, center = TRUE, scale = TRUE),
#          self_ref = scale(self_ref, center = TRUE, scale = TRUE)) %>%
#   ungroup()
df_scaled <- DATA_tmp
results_list <- list()

print(sprintf('addiction severity: %s', ADDICTION_MEASURE))
print('--------------------------------------------')
print('[1] with random intercept only (1 | subjID)')
print('--------------------------------------------')

model_mixed <- lmer(craving ~ self_ref + addiction_severity + self_ref * addiction_severity + (1 | subjID), data = df_scaled)
print(summary(model_mixed))
print('')
results_list[["model_mixed"]] <- summary(model_mixed)$coefficients
################################################################################





# CF) 
DATA <- df_all %>% filter(social == 'social')
run_mixed_effects_model(DATA = DATA, 'DSM.5_score')


DATA <- df_all %>% filter(social == 'alone')
run_mixed_effects_model(DATA = DATA, 'DSM.5_score')


DATA <- df_all %>% filter(food == 'food')
run_mixed_effects_model(DATA = DATA, 'DSM.5_score')


DATA <- df_all %>% filter(food == 'no food')
run_mixed_effects_model(DATA = DATA, 'DSM.5_score')


### CATEGORICAL ###
cutoff_dsm <- 4
MEASURE_1 = 'self_ref'
MEASURE_2 = 'craving'
XLAB = 'self-relatedness'
YLAB = 'craving'



group = 'low_dsm'
DATA <- df_all %>% filter(DSM.5_score < cutoff_dsm)
savename <- sprintf("1_linegraph_%s_%s_n%i_%s.png", MEASURE_1, MEASURE_2, length(subj_list), group)
p1 <- draw_linear_mixed_effects(DATA, MEASURE_1, MEASURE_2, XLAB, YLAB, savename) + ggtitle("Low AUD severity")

group = 'high_dsm'
DATA <- df_all %>% filter(DSM.5_score >= cutoff_dsm)
savename <- sprintf("1_linegraph_%s_%s_n%i_%s.png", MEASURE_1, MEASURE_2, length(subj_list), group)
p2 <- draw_linear_mixed_effects(DATA, MEASURE_1, MEASURE_2, XLAB, YLAB, savename) + ggtitle("High AUD severity")

a <- grid.arrange(p1, p2, ncol = 2)
savename <- sprintf("1_linegraph_%s_%s_n%i_%s.png", MEASURE_1, MEASURE_2, length(subj_list), 'CATE_dsm')
ggsave(file.path(save_path, savename), a, width = 10, height=5)#, device = "pdf")


## Check outliers ##
df_mean %>% filter(mean_craving < -3)

df_all %>% filter(subjID == 'sub-ALC065') %>% select(craving)
