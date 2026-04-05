FONTSIZE_axis_title = 26
FONTSIZE = 20
FONTSIZE_annotate = 9
SAVE_WIDTH = 5.5
SAVE_HEIGHT = 5.5

plot_barplot_by_group <- function(DATA, MEASURE, ALC_CRIT, YLAB){
  summary_df <- DATA %>%
    group_by(alc_group) %>%
    summarise(
      n = n(),
      mean = mean(eval(parse(text = MEASURE))), 
      sd = sd(eval(parse(text = MEASURE))), 
      se = sd/sqrt(n)
    ) 
  
  t_test_results <- t.test(DATA %>% filter(alc_group == 'low-risk') %>% dplyr::select(c(MEASURE)),
                           DATA %>% filter(alc_group == 'high-risk') %>% dplyr::select(c(MEASURE)))
  
  
  p <- ggplot(summary_df, aes(x = alc_group, y = mean, fill = alc_group)) +
    geom_col(width = 0.7) +
    geom_errorbar(aes(x = alc_group, ymin = mean-se, ymax = mean + se), size = 0.5, width = 0.2)  + 
    geom_text(aes(label = sprintf('Mean=%.2f\n(se=%.2f)', round(mean, 2), round(se, 2)),#paste('n =', n, '\nMean =', round(mean, 2)), 
                  vjust = 1.5), color = "white", size = 6, fontface = "italic") +
    labs(x = ALC_CRIT, y = YLAB) +
    scale_fill_manual(values = c("low-risk" = c_palette[1], "high-risk" = c_palette[2])) +
    theme_classic() +
    theme(

      axis.text= element_text(size = fontsize),
      axis.title = element_text(size = fontsize* 1.5),
      legend.position = "none"
    )
  
  ypos <- max(summary_df %>% mutate(ge = mean + se) %>% dplyr::select(ge))
  
  if (t_test_results$p.value < 0.05){
    p <- p + geom_signif(comparisons = list(c('low-risk', 'high-risk')), 
                         map_signif_level = TRUE, annotations = c('*'), 
                         tip_length = 0, y_position = ypos*1.1, 
                         textsize = 12, fontface = "bold") + ylim(0, ypos + 2)
  }
  
  n_subj <- length(unique(DATA$subjID))
  ggsave(file.path(save_path, sprintf('1_compare_%s_n%d.pdf', MEASURE, n_subj)), p, width = 5, height=5, device = "pdf")
  
  print(t_test_results)
  return(p)
  
}


plot_scatterplot <- function(DATA, MEASURE_1, MEASURE_2, XLAB, YLAB){
  # correlation testing 
  
  
  stats_pearson <- get_corr_stats_pearson(DATA, MEASURE_1, MEASURE_2)
  stats_spearman <- get_corr_stats_spearman(DATA, MEASURE_1, MEASURE_2)
  # stats_low <- get_corr_stats(DATA %>% filter(alc_group == 'low-risk'), MEASURE_1, MEASURE_2)
  # stats_high <- get_corr_stats(DATA %>% filter(alc_group == 'high-risk'), MEASURE_1, MEASURE_2)
  
  report <- stats_pearson
  # report <- paste0('pearson: ', stats_pearson, '\nspearman: ', stats_spearman)
  
  # plot 
  p <- ggplot(DATA, aes(x=eval(parse(text = MEASURE_1)), y=eval(parse(text = MEASURE_2)))) +
    # geom_point(size=2.5 ,shape = 19, aes(color = alc_group), alpha = 0.5) +
    geom_point(size=6 ,shape = 19,  alpha = 0.3) +
    stat_smooth(method = lm, se = FALSE, color = "black", size = 2.5, alpha = 0.8) + 
    
    # stat_smooth(method = lm, se = FALSE, size = 1.5, aes(color = alc_group), alpha = 0.8) + 
    annotate("text", x = -Inf, y = Inf, label = report, size = FONTSIZE_annotate, color = "black", fontface = 'bold',
             hjust = -0.1, vjust = 1.5) + 
    # ggtitle(report)+
    xlab(XLAB) + 
    ylab(YLAB) + 
    # scale_color_manual(values = c(c_palette[1], c_palette[2])) +
    theme_classic() + 
    theme(axis.text= element_text(size = FONTSIZE),
          axis.title = element_text(size = FONTSIZE_axis_title, face = "bold"),
          legend.position = "none",
          panel.border = element_blank(),  # Remove default panel border
          axis.line = element_line(color = "black", size = 2),  # Set color for axis lines
          axis.ticks = element_line(color = "black", size = 2),  # Set color for axis ticks
          )
  
  # save
  # savename <- paste0("2_scatter_", MEASURE_1, "-", MEASURE_2, ".png")
  nsubj <- length(unique(DATA$subjID))
  savename <- sprintf("0_scatter_%s_%s_n%d.png", MEASURE_1, MEASURE_2, nsubj)
  # ggsave(file.path(save_path, savename), width = 6, height=6, device = 'pdf', 
  # dpi = 300)
  ggsave(file.path(save_path, savename), p, width = SAVE_WIDTH, height = SAVE_HEIGHT)
  
  
  return(p)
}


draw_linear_mixed_effects <- function(DATA, MEASURE_1, MEASURE_2, XLAB, YLAB, savename){
  # 1. Compute correlation for each subjID
  # correlation_data <- DATA %>%
  #   group_by(subjID) %>%
  #   summarize(correlation = cor(eval(parse(text = MEASURE_1)), eval(parse(text = MEASURE_2))))

  # ignoring if sd == 0 
  correlation_data <- DATA %>%
    group_by(subjID) %>%
    summarize(
      correlation = {
        if (sd(eval(parse(text = MEASURE_1))) != 0 && sd(eval(parse(text = MEASURE_2))) != 0) {
          cor(eval(parse(text = MEASURE_1)), eval(parse(text = MEASURE_2)))
        } else {
          NA  # Set correlation to NA if standard deviation is zero
        }
      },
      .groups = 'drop'  # To avoid grouping by 'subjID' in further operations
    ) %>%
    filter(!is.na(correlation))  # Remove NA correlations
  
  t_test_result <- t.test(correlation_data$correlation, mu = 0) # test if the mean correlation is different from zero
  p_value <- t_test_result$p.value
  
  # 2. Get mean and sd of the correlation
  mean_corr <- mean(correlation_data$correlation, na.rm = TRUE)
  sd_corr <- sd(correlation_data$correlation, na.rm = TRUE)
  p_val_label <- paste0("Mean corr = ", round(mean_corr, 2), " (p = ", format(p_value, digits = 2, scientific = TRUE), ")")
  if (p_value < 0.001){
    # p_val_label <- paste0("Mean \u03B2 = ", round(mean_corr, 2), " (p < 0.001)*")
    p_val_label <- paste0("Mean r = ", round(mean_corr, 2), " (p < 0.001)*")
  }
  p <- ggplot(DATA, aes(x=eval(parse(text = MEASURE_1)), y=eval(parse(text = MEASURE_2)), color = subjID)) +
    geom_point(alpha = 0) + 
    geom_smooth(method = 'lm', se = FALSE, alpha = 0.3) + 
    labs(x = XLAB, y = YLAB) + 
    scale_color_grey() + 
    annotate("text", x = -Inf, y = Inf, 
             color = "black",
             # label = paste0("Mean corr = ", round(mean_corr, 2), 
             #                " (sd = ", round(sd_corr, 2), ")",
             #                "\n", "  (p = ", format(p_value, digits = 2, scientific = TRUE), ")"), 
             label = p_val_label, fontface = 'bold',
             hjust = -0.05, vjust = 1.5, size = FONTSIZE_annotate) + # Annotate mean, sd, and p-value in the left top corner

  
    theme(panel.grid.major = element_blank(),  # Remove major grid lines
          panel.grid.minor = element_blank(),  # Remove minor grid lines
          panel.border = element_blank(),  # Remove panel borders
          axis.line = element_line(color = "black", size = 2),  # Set color for axis lines
          axis.ticks = element_line(color = "black", size = 2),  # Set color for axis ticks
          panel.background = element_rect(fill = "white"),  # Set background color to white
          legend.position="none",
          axis.text.x = element_text(size = FONTSIZE),  # Increase font size for x-axis labels
          axis.text.y = element_text(size = FONTSIZE),  # Increase font size for y-axis labels
          axis.title = element_text(size = FONTSIZE_axis_title, face = 'bold'))
  
  ggsave(file.path(save_path, savename), p, width = SAVE_WIDTH, height = SAVE_HEIGHT)
  return(p)
}



library(lmerTest)
run_mixed_effects_model <- function(DATA, ADDICTION_MEASURE){
  DATA_tmp <- DATA %>% 
    mutate(addiction_severity = eval(parse(text=ADDICTION_MEASURE))) %>%
    dplyr::select(subjID, craving, self_ref, addiction_severity, stim)
  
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
  

  
  print(sprintf('addiction severity: %s', ADDICTION_MEASURE))
  print('--------------------------------------------')
  print('[2] without interaction term, with random interecept  (1 | subjID)')
  print('--------------------------------------------')
  model_mixed_wo_it <- lmer(craving ~ self_ref + addiction_severity + (1 | subjID), data = df_scaled)
  print(summary(model_mixed_wo_it))
  print('')
  results_list[["model_mixed_wo_it"]] <- summary(model_mixed_wo_it)$coefficients
  
  
  
  print('')
  print('--------------------------------------------')
  print('[3] with random slope & intercept only (self_ref | subjID)')
  print('--------------------------------------------')
  
  model_mixed_2 <- lmer(craving ~ self_ref + addiction_severity + self_ref * addiction_severity + (self_ref | subjID), data = df_scaled)
  print(summary(model_mixed_2))
  results_list[["model_mixed_2"]] <- summary(model_mixed_2)$coefficients
  
  
  print('')
  print('--------------------------------------------')
  print('[4] without interaction term, with random slope & intercept only (self_ref | subjID)')
  print('--------------------------------------------')
  
  model_mixed_2_wo_it <- lmer(craving ~ self_ref + addiction_severity + (self_ref | subjID), data = df_scaled)
  print(summary(model_mixed_2_wo_it))
  results_list[["model_mixed_2_wo_it"]] <- summary(model_mixed_2_wo_it)$coefficients
  
  save_fixed_effects(results_list, ADDICTION_MEASURE)
  
}

save_fixed_effects <- function(results_list, ADDICTION_MEASURE, save_dir = './tables/') {
  if (ADDICTION_MEASURE == 'PC1_AUD'){
    LABEL <- 'pca'
  } else if (ADDICTION_MEASURE == 'DSM.5_score'){
    LABEL <- 'dsm'
  }
  
  model_counter <- 1
  for (model_name in names(results_list)) {
    results <- results_list[[model_name]]
    results_df <- as.data.frame(results)
    
    # Round to 3 decimal places
    results_df <- results_df %>%
      mutate(across(c(Estimate, `Std. Error`, `t value`, `Pr(>|t|)`), \(x) round(x, 3))) %>%
      rownames_to_column(var = "Variable") %>%
      filter(Variable != "(Intercept)") %>%
      rename(
        `beta coefficient` = Estimate,
        `standard error` = `Std. Error`,
        `t value` = `t value`,
        `p-value` = `Pr(>|t|)`
      ) %>%
      dplyr::select(Variable, `beta coefficient`, `standard error`, `t value`, `p-value`)
    
    # Add significance column
    results_df <- results_df %>%
      mutate(Significance = ifelse(`p-value` < 0.05, '*', ''))
    
    savename <- sprintf("0_%s_%i_%s.csv", LABEL, model_counter, model_name)
    savepath <- file.path(save_dir, savename)
    write.csv(results_df, savepath, row.names = FALSE)
    model_counter <- model_counter + 1
  }
}



############################## ######################################## 
############################## mediation ##############################
############################## ######################################## 

library(mediation)
run_mediation_analysis <- function(DATA, X_colname, Y_colname, M_colname, save_path, SAVE_csv = 0, n_bootstrap = 10000){
  
  # M ~ X
  X <- DATA %>% pull(X_colname)
  Y <- DATA %>% pull(Y_colname)
  M <- DATA %>% pull(M_colname)
  
  mediator_model <- lm(M ~ X, data = DATA)
  model_summary <- summary(mediator_model)
  coefficients_table <- model_summary$coefficients
  coef_X_to_M <- coefficients_table["X", "Estimate"]
  pval_X_to_M <- coefficients_table["X", "Pr(>|t|)"]
  confint_X_to_M <- confint(mediator_model, "X", level = 0.95)
  
  # Y ~ X + M 
  outcome_model <- lm(Y ~ X + M, data = DATA)
  model_summary <- summary(outcome_model)
  coefficients_table <- model_summary$coefficients
  coef_X_to_Y <- coefficients_table["X", "Estimate"]
  pval_X_to_Y <- coefficients_table["X", "Pr(>|t|)"]
  confint_X_to_Y <- confint(outcome_model, "X", level = 0.95)
  coef_M_to_Y <- coefficients_table["M", "Estimate"]
  pval_M_to_Y <- coefficients_table["M", "Pr(>|t|)"]
  confint_M_to_Y <- confint(outcome_model, "M", level = 0.95)
  
  # test mediation 
  mediation_result <- mediate(mediator_model, outcome_model, treat = "X", mediator = "M", boot = TRUE, sims = n_bootstrap)
  summary(mediation_result)
  summary_mediation <- summary(mediation_result)
  # Extract the ACME
  acme_estimate <- summary_mediation$d0
  acme_ci_lower <- summary_mediation$d0.ci[1]
  acme_ci_upper <- summary_mediation$d0.ci[2]
  acme_p_value <- summary_mediation$d0.p
  # Extract the Total Effect
  total_effect_estimate <- summary_mediation$tau.coef
  total_effect_ci_lower <- summary_mediation$tau.ci[1]
  total_effect_ci_upper <- summary_mediation$tau.ci[2]
  total_effect_p_value <- summary_mediation$tau.p
  
  # create table 
  results_df <- data.frame(
    Row = c("M~X", "Y~[X]+M", "Y~X+[M]", "Total Effect", "ACME"),
    Var = c(paste0(M_colname, '~', X_colname), paste0(Y_colname, '~', X_colname), paste0(Y_colname, '~', M_colname), " ", " "),
    Coef = round(c(coef_X_to_M, coef_X_to_Y, coef_M_to_Y, total_effect_estimate, acme_estimate), 3),
    CI_2.5 = round(c(confint_X_to_M[1], confint_X_to_Y[1], confint_M_to_Y[1], total_effect_ci_lower, acme_ci_lower), 3),
    CI_97.5 = round(c(confint_X_to_M[2], confint_X_to_Y[2], confint_M_to_Y[2], total_effect_ci_upper, acme_ci_upper), 3),
    Pval = round(c(pval_X_to_M, pval_X_to_Y, pval_M_to_Y, total_effect_p_value, acme_p_value), 3),
    Pval_org = c(pval_X_to_M, pval_X_to_Y, pval_M_to_Y, total_effect_p_value, acme_p_value)
  )
  
  if (SAVE_csv == 1){
    savename <- sprintf('0_mediation_result_%s_%s+%s_n%i.csv', Y_colname, M_colname, X_colname, n_bootstrap)
    write.csv(results_df, file.path(save_path, savename), row.names = FALSE)
  }
  
  print(sprintf("[Y: %s] ~ [M: %s] + [X: %s]", Y_colname, M_colname, X_colname))
  print(results_df)
  
  return(results_df)
}


#####
check_sig <- function(pval){
  if (pval < 0.001){
    pval <- '(p < 0.001)***'
  } else if (pval < 0.005){
    pval <- '(p < 0.005)**'
  } else if (pval < 0.05){
    pval <- '(p < 0.05)*'
  } else {
    pval <- paste0('(p = ', round(pval,3), ')')
  }
  return(pval)
}

get_corr_stats_spearman <- function(DATA, MEASURE_1, MEASURE_2){
  
  test_rlt <- cor.test(x = DATA %>% pull(MEASURE_1), 
                       y = DATA %>% pull(MEASURE_2),
                       method = 'spearman')
  p_val <- test_rlt$p.value
  p_val <- check_sig(p_val)
  corr_coef <- round(test_rlt$estimate, 2)
  # stats <- paste0('p ', p_val, '\n(r=', corr_coef, ')') # two lines
  stats <- paste0('r = ', corr_coef, ' ', p_val) # single line
  
  return(stats)
}

get_corr_stats_pearson <- function(DATA, MEASURE_1, MEASURE_2){
  
  test_rlt <- cor.test(x = DATA %>% pull(MEASURE_1), 
                       y = DATA %>% pull(MEASURE_2),
                       method = 'pearson')
  p_val <- test_rlt$p.value
  p_val <- check_sig(p_val)
  corr_coef <- round(test_rlt$estimate, 2)
  # stats <- paste0('p ', p_val, '\n(r=', corr_coef, ')') # two lines
  stats <- paste0('r = ', corr_coef, ' ', p_val) # single line
  
  return(stats)
}


## OLD codes ##


# plot_scatterplot_old <- function(DATA, MEASURE_1, MEASURE_2, XLAB, YLAB){
#   # correlation testing 
#   
#   
#   stats_pearson <- get_corr_stats_pearson(DATA, MEASURE_1, MEASURE_2)
#   stats_spearman <- get_corr_stats_spearman(DATA, MEASURE_1, MEASURE_2)
#   # stats_low <- get_corr_stats(DATA %>% filter(alc_group == 'low-risk'), MEASURE_1, MEASURE_2)
#   # stats_high <- get_corr_stats(DATA %>% filter(alc_group == 'high-risk'), MEASURE_1, MEASURE_2)
#   
#   report <- paste0('pearson: ', stats_pearson, '\nspearman: ', stats_spearman)
#   
#   # plot 
#   p <- ggplot(DATA, aes(x=eval(parse(text = MEASURE_1)), y=eval(parse(text = MEASURE_2)))) +
#     # geom_point(size=2.5 ,shape = 19, aes(color = alc_group), alpha = 0.5) +
#     geom_point(size=2.5 ,shape = 19,  alpha = 0.5) +
#     stat_smooth(method = lm, se = FALSE, color = "black", size = 2.5, alpha = 0.8) + 
#     
#     # stat_smooth(method = lm, se = FALSE, size = 1.5, aes(color = alc_group), alpha = 0.8) + 
#     annotate("text", x = -Inf, y = Inf, label = report, size = FONTSIZE_annotate, color = "blue",
#              hjust = -0.1, vjust = 1.5) + 
#     # ggtitle(report)+
#     xlab(XLAB) + 
#     ylab(YLAB) + 
#     # scale_color_manual(values = c(c_palette[1], c_palette[2])) +
#     theme_classic() + 
#     theme(axis.text= element_text(size = FONTSIZE),
#           axis.title = element_text(size = FONTSIZE_axis_title, face = "bold"),
#           legend.position = "none")
#   
#   # save
#   # savename <- paste0("2_scatter_", MEASURE_1, "-", MEASURE_2, ".png")
#   nsubj <- length(unique(DATA$subjID))
#   savename <- sprintf("0_scatter_%s_%s_n%d.png", MEASURE_1, MEASURE_2, nsubj)
#   # ggsave(file.path(save_path, savename), width = 6, height=6, device = 'pdf', 
#          # dpi = 300)
#   ggsave(file.path(save_path, savename), p, width = SAVE_WIDTH, height = SAVE_HEIGHT)
#   
#   
#   return(p)
# }


# plot_scatterplot_v2 <- function(DATA, MEASURE_1, MEASURE_2, XLAB, YLAB){
#   
#   # Define colors
#   C_high <- '#bf500b'
#   C_low <- '#1c4999'
#   
#   
#   # Correlation statistics
#   stats_pearson <- get_corr_stats_pearson(DATA, MEASURE_1, MEASURE_2)
#   stats_spearman <- get_corr_stats_spearman(DATA, MEASURE_1, MEASURE_2)
#   # stats_low <- get_corr_stats(DATA %>% filter(alc_group == 'low-risk'), MEASURE_1, MEASURE_2)
#   # stats_high <- get_corr_stats(DATA %>% filter(alc_group == 'high-risk'), MEASURE_1, MEASURE_2)
#   
#   report <- paste0('pearson: ', stats_pearson, '\nspearman: ', stats_spearman)
#   
#   # Plot
#   p <- ggplot(DATA, aes(x=eval(parse(text = MEASURE_1)), y=eval(parse(text = MEASURE_2)), color = color_group)) +
#     geom_point(size=2.5, shape = 19, alpha = 0.8) +
#     stat_smooth(method = lm, se = FALSE, color = "black", size = 2.5, alpha = 0.8) + 
#     annotate("text", x = -Inf, y = Inf, label = report, size = FONTSIZE_annotate, color = "blue",
#              hjust = -0.1, vjust = 1.5) + 
#     xlab(XLAB) + 
#     ylab(YLAB) + 
#     scale_color_manual(values = c('high' = C_high, 'low' = C_low)) + 
#     theme_classic() + 
#     theme(axis.text= element_text(size = FONTSIZE),
#           axis.title = element_text(size = FONTSIZE_axis_title, face = "bold"),
#           legend.position = "none")
#   
#   # Save
#   nsubj <- length(unique(DATA$subjID))
#   savename <- sprintf("0_scatter_%s_%s_n%d_v2.png", MEASURE_1, MEASURE_2, nsubj)
#   # ggsave(file.path(save_path, savename), p, width = 6, height = 6, device = 'pdf', dpi = 300)
#   ggsave(file.path(save_path, savename), p, width = SAVE_WIDTH, height = SAVE_HEIGHT)
#   
#   
#   return(p)
# }



