

plot_histogram <- function(DATA, MEASURE, BINWIDTH = 5, CUTOFF=NA){
  p <- DATA %>% ggplot(aes(x=eval(parse(text = MEASURE)))) + 
    geom_histogram(binwidth = BINWIDTH, 
                   color = 'black', 
                   fill = 'snow3') +
    theme_classic() + 
    xlab(MEASURE) + 
    ylab('frequency')+
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize * 1.5),
          legend.position = "none")
  if (is.na(CUTOFF) == FALSE){
    p <- p + geom_vline(aes(xintercept = CUTOFF), color = "red", linetype = "dashed", size = 1)
  }
  
  return(p) 
}

# plot_bargraph <- function(DATA, MEASURE){
#   DATA %>% select(eval(parse(text = MEASURE))) %>% group_by(eval(parse(text = MEASURE))) %>% count() %>%
#     ggplot(aes(x=eval(parse(text = MEASURE)), y = n, fill = eval(parse(text = MEASURE)))) + 
#     geom_col(aes(fill = eval(parse(text = MEASURE))), width = 0.7) + 
#     scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
#     geom_text(aes(label = paste('n = ', n, sep='')), vjust = 1.5, colour = "white", size = 8, fontface = "italic") + 
#     theme_classic() + 
#     theme(axis.text= element_text(size = fontsize),
#           axis.title = element_text(size = 0),
#           legend.position = "none")  
#   
#   return(p)
#   
# }



plot_barplot_by_group <- function(DATA, MEASURE){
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
    labs(x = 'Group', y = MEASURE) +
    scale_fill_manual(values = c("low-risk" = c_palette[1], "high-risk" = c_palette[2])) +
    theme_classic() +
    theme(
      axis.text = element_text(size = fontsize),
      axis.title = element_text(size = fontsize * 1.5),
      legend.position = "none"
    )
  
  ypos <- max(summary_df %>% mutate(ge = mean + se) %>% dplyr::select(ge))
  
  if (t_test_results$p.value < 0.05){
    p <- p + geom_signif(comparisons = list(c('low-risk', 'high-risk')), map_signif_level = TRUE, annotations = c('*'), tip_length = 0, y_position = ypos, textsize = 12, fontface = "bold") + ylim(0, ypos*1.2)
  }
  
  # ggsave(file.path(save_path, sprintf('1_compare_%s_n%d.pdf', MEASURE, nrow(DATA))), p, width = 5, height=5, device = "pdf")
  
  print(t_test_results)
  return(p)
  
}


plot_scatterplot_PCA <- function(DATA, MEASURE_1, MEASURE_2, XLAB, YLAB){
  # correlation testing 
  
  
  stats_total <- get_corr_stats(DATA, MEASURE_1, MEASURE_2)
  # stats_low <- get_corr_stats(DATA %>% filter(alc_group == 'low-risk'), MEASURE_1, MEASURE_2)
  # stats_high <- get_corr_stats(DATA %>% filter(alc_group == 'high-risk'), MEASURE_1, MEASURE_2)
  
  report <- paste0('total: ', stats_total)
  # '\nlow-risk: ', stats_low,
  # '\nhigh-risk: ', stats_high
  # )
  
  # plot 
  xmax <- max(DATA %>% dplyr::select(MEASURE_1))
  xmin <- min(DATA %>% dplyr::select(MEASURE_1))
  
  ymin <- min(DATA %>% dplyr::select(MEASURE_2))
  xpos <- (xmin + xmax)/2
  if (ymin > 0){
    ypos <- ymin * 1.3
  } else{
    ypos <- ymin* 0.7
  }
  
  
  p <- ggplot(DATA, aes(x=eval(parse(text = MEASURE_1)), y=eval(parse(text = MEASURE_2)))) +
    # geom_point(size=2.5 ,shape = 19, aes(color = alc_group), alpha = 0.5) +
    geom_point(size=2.5 ,shape = 19,  alpha = 0.5) +
    stat_smooth(method = lm, se = FALSE, color = "black", size = 2.5, alpha = 0.8) + 
    
    # stat_smooth(method = lm, se = FALSE, size = 1.5, aes(color = alc_group), alpha = 0.8) + 
    annotate("text", x = xpos, y = ypos, label = report, size = 5, color = "blue") + 
    # ggtitle(report)+
    xlab(XLAB) + 
    ylab(YLAB) + 
    # scale_color_manual(values = c(c_palette[1], c_palette[2])) +
    theme_classic() + 
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          legend.position = "None")
  
  # save
  # savename <- paste0("2_scatter_", MEASURE_1, "-", MEASURE_2, ".png")
  nsubj <- length(unique(DATA$subjID))
  savename <- sprintf("5_%s_scatter_%s_n%d.pdf", MEASURE_2, MEASURE_1, nsubj)
  ggsave(file.path(save_path, savename), width = 5, height=5, device = 'pdf')
  
  return(p)
}


plot_scatterplot <- function(DATA, MEASURE_1, MEASURE_2){
  # correlation testing 
  stats_total <- get_corr_stats(DATA, MEASURE_1, MEASURE_2)
  stats_low <- get_corr_stats(DATA %>% filter(alc_group == 'low-risk'), MEASURE_1, MEASURE_2)
  stats_high <- get_corr_stats(DATA %>% filter(alc_group == 'high-risk'), MEASURE_1, MEASURE_2)
  
  report <- paste0('total: ', stats_total,
                   '\nlow-risk: ', stats_low,
                   '\nhigh-risk: ', stats_high
                   )
  
  # plot 
  p <- ggplot(DATA, aes(x=eval(parse(text = MEASURE_1)), y=eval(parse(text = MEASURE_2)))) +
    geom_point(size=3 ,shape = 19, aes(color = alc_group)) +
    geom_smooth(method = lm, se = FALSE, color = "black") + 
    
    geom_smooth(method = lm, se = FALSE, aes(color = alc_group)) + 
    ggtitle(report)+
    xlab(MEASURE_1) + 
    ylab(MEASURE_2) + 
    scale_color_manual(values = c(c_palette[1], c_palette[2])) +
    theme_classic() + 
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          legend.position = "None")
  
  # save
  # savename <- paste0("2_scatter_", MEASURE_1, "-", MEASURE_2, ".png")
  nsubj <- length(unique(DATA$subjID))
  savename <- sprintf("2_scatter_%s_%s_n%d.png", MEASURE_1, MEASURE_2, nsubj)
  ggsave(file.path(save_path, savename), width = 5, height=5.5)
  
  return(p)
}

plot_scatterplot_by_COND <- function(DATA, CONDITION, COND_1, COND_2, MEASURE_1, MEASURE_2, XMIN = NA, XMAX = NA, YMIN = NA, YMAX = NA){
  DATA_COND1 <- DATA %>% 
    filter(eval(parse(text=CONDITION)) == COND_1) %>%
    group_by(subjID) %>%
    dplyr::summarize(craving_mean = mean(craving), 
              craving_sd = sd(craving),
              self_ref_mean = mean(self_ref),
              self_ref_sd = sd(self_ref),
    ) %>%
    inner_join(df_survey, by='subjID')
  
  p1 <- plot_scatterplot(DATA_COND1, MEASURE_1, MEASURE_2)
  
  DATA_COND2 <- DATA %>% 
    filter(eval(parse(text=CONDITION)) == COND_2) %>%
    group_by(subjID) %>%
    dplyr::summarize(craving_mean = mean(craving), 
              craving_sd = sd(craving),
              self_ref_mean = mean(self_ref),
              self_ref_sd = sd(self_ref)
    ) %>%
    inner_join(df_survey, by='subjID')
  
  p2 <- plot_scatterplot(DATA_COND2, MEASURE_1, MEASURE_2)
  
  if (is.na(YMIN) == FALSE){
    p1 <- p1 + ylim(c(YMIN, YMAX))
    p2 <- p2 + ylim(c(YMIN, YMAX))
  }
  if (is.na(XMIN) == FALSE){
    p1 <- p1 + xlim(c(XMIN, XMAX))
    p2 <- p2 + xlim(c(XMIN, XMAX))
  }
  
  
  a<- grid.arrange(p1, p2, ncol = 2,
                   top = text_grob(paste0(COND_1, ' (left), ', COND_2, ' (right)')))
          
  # save
  # savename <- paste0("1_scatter_by_", CONDITION, '_', MEASURE_1, "-", MEASURE_2, ".png")
  nsubj <- length(unique(DATA$subjID))
  savename <- sprintf("2_scatter_by_%s_%s_%s_n%d.png", CONDITION, MEASURE_1, MEASURE_2, nsubj)
  ggsave(file.path(save_path, savename), a, width = 10, height=5)
  
  return(a)  
}



# DATA %>% ggboxplot(x = 'alc_group', y = 'craving_mean', fill = 'alc_group') 
# ggpubr ref: http://www.sthda.com/english/articles/24-ggpubr-publication-ready-plots/76-add-p-values-and-significance-levels-to-ggplots/
# plot_barplot <- function(DATA, MEASURE){
#   DATA <- DATA %>% select(c('alc_group', MEASURE))
#   
#   label_y_val <- ceiling(max(DATA %>% pull(MEASURE)))
#   
#   p <- DATA %>% ggbarplot(x = 'alc_group', y = MEASURE, fill = 'alc_group', add = "mean_se") + 
#     scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
#     stat_compare_means(aes(group = alc_group),  label = 'p.format', method = "t.test", label.y = label_y_val, size = fontsize*0.25) +
#     theme_classic() +
#     ylab(MEASURE) +
#     theme(axis.text= element_text(size = fontsize),
#           axis.title = element_text(size = fontsize* 1.5),
#           legend.position = "none")
#   
#   # save
#   savename <- paste0("2_barplot_groupDiff_", MEASURE, ".png")
#   ggsave(file.path(save_path, savename), width = 5, height=5)
#   
#   return(p)
# }

# => ex) # plot_barplot(DATA = df_movie_avg_subj, MEASURE = 'PACS.K')



# 3_
bar_graph_basic <- function(DATA, MEASURE){
  p <- DATA %>% ggplot(aes(x = stim, y = eval(parse(text=MEASURE)))) + 
    geom_bar(stat = 'summary', fun = 'mean') + 
    geom_errorbar(stat = "summary", fun.data = "mean_se", width = 0.2) + 
    ylab(MEASURE) + theme_minimal() + 
    theme(legend.position="bottom")
  
  return(p)
}

plot_bar_w_scatter <- function(DATA, MEASURE, TYPE, Y_MIN, Y_MAX){
  p <- DATA %>% filter(type == TYPE) %>% ggplot(aes(x=stim, y=eval(parse(text=MEASURE)))) + 
    geom_bar(stat = "summary",  position = "dodge", fun = 'mean') + 
    stat_summary(fun.data = mean_se, geom = "errorbar", width = 0.5) + 
    geom_dotplot(binaxis = 'y', stackdir= 'center', binwidth = 0.4, aes(fill = alc_group), color= 'black') + 
    scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
    theme_minimal() +
    ylim(Y_MIN, Y_MAX) + 
    ylab(MEASURE) + 
    xlab('stimuli') +
    ggtitle(TYPE) + 
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          title = element_text(size = fontsize *1.5),
          legend.title=element_blank()
          )
  
  # save
  savename <- paste0("3_barplot_w_scatter_", MEASURE, "_", TYPE, ".png")
  ggsave(file.path(save_path, savename), width = 8, height=4)

  return(p)
}

plot_bar_w_scatter_by_group <- function(DATA, MEASURE, TYPE, Y_MIN, Y_MAX){
  p <- DATA %>% filter(type == TYPE) %>% ggplot(aes(x=stim, y=eval(parse(text=MEASURE)))) + 
    geom_bar(stat = "summary",  position = position_dodge(), fun = 'mean', aes(fill = alc_group)) + 
    stat_summary(fun.data = mean_se, geom = "errorbar", width = 0.5, aes(color = alc_group), position = position_dodge(width=1)) + 
    # geom_dotplot(binaxis = 'y', stackdir= 'center', binwidth = 0.4, aes(fill = alc_group), color= 'black', position = position_dodge(width=1)) + 
    scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
    scale_color_manual(values = c('black', 'black')) + 
    theme_minimal() +
    ylim(Y_MIN, Y_MAX) + 
    ylab(MEASURE) + 
    xlab('stimuli') +
    ggtitle(TYPE) + 
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          title = element_text(size = fontsize *1.5),
          legend.title=element_blank()
    )
  
  # save
  savename <- paste0("3_barplot_w_scatter_by_group_", MEASURE, "_", TYPE, ".png")
  ggsave(file.path(save_path, savename), width = 8, height=4)
  
  return(p)
}


plot_bar_w_scatter_by_COND <- function(DATA, MEASURE, TYPE, CONDITION, Y_MIN, Y_MAX){
  l1<- unique(DATA %>% pull('alc_group'))
  l2 <- unique(DATA %>% pull(CONDITION))
  fill_list <- append( as.character(l1), as.character(l2))
  
  p <- DATA %>% filter(type == TYPE) %>% ggplot(aes(x=stim, y=eval(parse(text=MEASURE)))) + 
    geom_bar(stat = "summary",  position = "dodge", fun = 'mean', aes(fill = eval(parse(text=CONDITION)))) + 
    stat_summary(fun.data = mean_se, geom = "errorbar", width = 0.5) + 
    geom_dotplot(binaxis = 'y', stackdir= 'center', binwidth = 0.4, aes(fill = alc_group), color= 'black') + 
    scale_fill_manual(breaks = fill_list,
                      values = c(c_palette[1], c_palette[2], 'dark grey', 'black', 'khaki4', 'chocolate4')) + 
    theme_minimal() +
    ylim(Y_MIN, Y_MAX) +
    ylab(MEASURE) + 
    xlab('stimuli') +
    ggtitle(TYPE) + 
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          title = element_text(size = fontsize *1.5),
          legend.title=element_blank()
    )

  return(p)
  
}

plot_bar_compare_mean <- function(DATA, MEASURE, Y_LOC_group = NA, Y_LOC_each=NA){
  my_comparisons <- list(c("image", "movie"))
  
  label_y_val <- max(DATA %>% group_by(type) %>% summarise(mean = mean(eval(parse(text=MEASURE)))) %>% pull(mean))
  y_loc_group <- label_y_val * 1.2
  y_loc_each <- label_y_val * 1.1
  
  if (is.na(Y_LOC_group) == FALSE){
    y_loc_group <- Y_LOC_group
  }
  if (is.na(Y_LOC_each) == FALSE){
    y_loc_each <- Y_LOC_each
  }
  
  p <- DATA %>% ggbarplot(x = 'type', y = MEASURE, fill = 'type', add = 'mean_se') + 
    scale_fill_manual(values = c('grey', "#444444")) + 
    stat_compare_means(comparisons = my_comparisons, label = 'p.signif', method = "t.test", label.y = y_loc_group, size = fontsize*0.25) +
    theme_minimal() +
    ylab(MEASURE) + 
    xlab('stimuli') +
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          title = element_text(size = fontsize *1.5),
          legend.title=element_blank(),
          legend.position="None"
    ) 
  
  return(p)
}

plot_bar_compare_mean_TYPE <- function(DATA, MEASURE, Y_LOC_group = NA, Y_LOC_each=NA){
  my_comparisons <- list(c("image", "movie"))
  
  label_y_val <- max(DATA %>% group_by(alc_group, type) %>% summarise(mean = mean(eval(parse(text=MEASURE)))) %>% pull(mean))
  y_loc_group <- label_y_val * 1.2
  y_loc_each <- label_y_val * 1.1
  
  if (is.na(Y_LOC_group) == FALSE){
    y_loc_group <- Y_LOC_group
  }
  if (is.na(Y_LOC_each) == FALSE){
    y_loc_each <- Y_LOC_each
  }
  
  p <- DATA %>% ggbarplot(x = 'type', y = MEASURE, fill = 'alc_group', add = 'mean_se', position = position_dodge(0.7)) + 
    stat_compare_means(aes(group = alc_group, label = sprintf("p = %5.4f", as.numeric(..p.format..))), method = "t.test", label.y = c(y_loc_each), size = fontsize*0.25) +
    stat_compare_means(comparisons = my_comparisons, label = 'p.signif', method = "t.test", label.y = y_loc_group, size = fontsize*0.25) +
    
    # stat_compare_means(comparisons = my_comparisons, label = 'p.format', method = "t.test", label.y = y_loc_group, size = fontsize*0.25) +
    scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
    scale_color_manual(values = c('black', 'black')) + 
    theme_minimal() +
    ylab(MEASURE) + 
    xlab('stimuli') +
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          title = element_text(size = fontsize *1.5),
          legend.title=element_blank(),
          legend.position="None"
    ) 
  return(p)
}

# Made for phd proposal (only show group difference but not image vs. movie difference)
plot_bar_compare_mean_TYPE_ver2 <- function(DATA, MEASURE, Y_LOC_group = NA, Y_LOC_each=NA){
  # my_comparisons <- list(c("low-risk", "high-risk"))
  
  label_y_val <- max(DATA %>% group_by(alc_group, type) %>% summarise(mean = mean(eval(parse(text=MEASURE)))) %>% pull(mean))
  y_loc_group <- label_y_val * 1.15
  # y_loc_each <- label_y_val * 1.1
  
  if (is.na(Y_LOC_group) == FALSE){
    y_loc_group <- Y_LOC_group
  }
  if (is.na(Y_LOC_each) == FALSE){
    y_loc_each <- Y_LOC_each
  }
  
  # stat_compare_means(aes(group = alc_group, label = sprintf("p = %5.4f", as.numeric(..p.format..))), method = "t.test", label.y = c(y_loc_each), size = fontsize*0.25) +
    
  p <- DATA %>% ggbarplot(x = 'type', y = MEASURE, fill = 'alc_group', add = 'mean_se', position = position_dodge(0.7)) + 
    # stat_compare_means(comparisons = my_comparisons, label = 'p.signif', method = "t.test", label.y = y_loc_group, size = fontsize*0.25) +
    stat_compare_means(aes(group = alc_group), label = 'p.signif' , method = "t.test", label.y = y_loc_group, size = fontsize*0.25, geom = "text") +
    
    # stat_compare_means(comparisons = my_comparisons, label = 'p.format', method = "t.test", label.y = y_loc_group, size = fontsize*0.25) +
    scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
    scale_color_manual(values = c('black', 'black')) + 
    theme_minimal() +
    ylab(MEASURE) + 
    xlab('stimuli') +
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          title = element_text(size = fontsize *1.5),
          legend.title=element_blank(),
          legend.position="None"
    ) 

  return(p)
}


plot_bar_compare_mean_COND <- function(DATA, MEASURE, CONDITION ,Y_LOC_group = NA, Y_LOC_each=NA){
  my_comparisons <- list(unique(DATA %>% pull(CONDITION)))

  label_y_val <- max(DATA %>% group_by(alc_group, eval(parse(text=CONDITION))) %>% summarise(mean = mean(eval(parse(text=MEASURE)))) %>% pull(mean))
  y_loc_group <- label_y_val * 1.2
  y_loc_each <- label_y_val * 1.1
  
  if (length(my_comparisons[[1]]) == 4){
    tmp_list <- my_comparisons[[1]]
    my_comparisons <- list(c(tmp_list[1], tmp_list[2]), 
                           c(tmp_list[1], tmp_list[3]),
                           c(tmp_list[1], tmp_list[4]),
                           c(tmp_list[2], tmp_list[3]),
                           c(tmp_list[2], tmp_list[4]),
                           c(tmp_list[3], tmp_list[4])
    )
    y_loc_group <- c(label_y_val * 1.2, 
                     label_y_val * 1.4, 
                     label_y_val * 2,
                     label_y_val * 1.8, 
                     label_y_val * 1.6,
                     label_y_val * 1.2)
  }
  
  if (length(my_comparisons[[1]]) == 3){
    tmp_list <- my_comparisons[[1]]
    my_comparisons <- list(c(tmp_list[1], tmp_list[2]), 
                           c(tmp_list[1], tmp_list[3]),
                           c(tmp_list[2], tmp_list[3])
    )
    y_loc_group <- c(label_y_val * 1.2, 
                     label_y_val * 1.4, 
                     label_y_val *1.6)
  }
  
  
  if (is.na(Y_LOC_group) == FALSE){
    y_loc_group <- Y_LOC_group
  }
  if (is.na(Y_LOC_each) == FALSE){
    y_loc_each <- Y_LOC_each
  }
  
  p <- DATA %>% ggbarplot(x = CONDITION, y = MEASURE, fill = 'alc_group', add = 'mean_se', position = position_dodge(0.7)) + 
    stat_compare_means(aes(group = alc_group, label = sprintf("p = %5.3f", as.numeric(..p.format..))), method = "t.test", label.y = c(y_loc_each), size = fontsize*0.25) +
    # stat_compare_means(comparisons = my_comparisons, label = 'p.format', method = "t.test", label.y = y_loc_group, size = fontsize*0.25) +
    # stat_compare_means(aes(group = alc_group, label = sprintf("p = %5.4f", as.numeric(..p.format..))), method = "t.test", label.y = c(y_loc_each), size = fontsize*0.25) +
    stat_compare_means(comparisons = my_comparisons, label = 'p.signif', method = "t.test", label.y = y_loc_group, size = fontsize*0.25, hide.ns = TRUE) +
    scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
    scale_color_manual(values = c('black', 'black')) + 
    theme_minimal() +
    ggtitle(CONDITION) + 
    ylab(MEASURE) + 
    xlab('condition') +
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          title = element_text(size = fontsize *1.5),
          legend.title=element_blank(),
          legend.position="None"
    ) 
  
  # savename <- paste0('3_barplot_compare_by_COND_', MEASURE, '.png')
  nsubj <- length(unique(DATA$subjID))
  savename <- sprintf('3_barplot_compare_by_%s_%s_n%d.png', CONDITION, MEASURE, nsubj)
  ggsave2(file.path(save_path, savename), p, width = 5, height = 5)
  
  return(p)
}

# 5_
plot_scatterplot_each_stim <- function(DATA, MEASURE_1, MEASURE_2){
  plots <- list() 
  stimlist <- unique(DATA %>% pull(stim))
  
  for (s in 1:length(stimlist)){
    STIM = stimlist[s]
    DATA_stim <- DATA %>% filter(stim == STIM)
    stats_stim <- get_corr_stats(DATA_stim, MEASURE_1, MEASURE_2)
    stats_low <- get_corr_stats(DATA_stim %>% filter(alc_group == 'low-risk'), MEASURE_1, MEASURE_2)
    stats_high <- get_corr_stats(DATA_stim %>% filter(alc_group == 'high-risk'), MEASURE_1, MEASURE_2)
    
    report <- paste0('stim', STIM, ': ', stats_stim,
                     '\nlow-risk: ', stats_low,
                     '\nhigh-risk: ', stats_high
    )
    
    
    p <- ggplot(DATA_stim, aes(x=eval(parse(text = MEASURE_1)), y=eval(parse(text = MEASURE_2)))) +
      geom_point(size=3 ,shape = 19, aes(color = alc_group)) +
      geom_smooth(method = lm, se = FALSE, color = "black") + 
      
      geom_smooth(method = lm, se = FALSE, aes(color = alc_group)) + 
      ggtitle(report)+
      xlab(MEASURE_1) + 
      ylab(MEASURE_2) + 
      scale_color_manual(values = c(c_palette[1], c_palette[2])) +
      theme_classic() + 
      theme(axis.text= element_text(size = fontsize),
            axis.title = element_text(size = fontsize* 1.5),
            legend.position = "None")  
    
    plots[[s]] <- p
  }
  
  a <- grid.arrange(grobs = plots)
  savename <- paste0("5_scatter_", MEASURE_1, "-", MEASURE_2, ".png")
  ggsave(file.path(save_path, savename), a, width = 15, height=15)  
  
  return(a)
}


# 6_
plot_bar_order <- function(DATA, MEASURE){
  p <- DATA %>% ggplot(aes(x = order, y = eval(parse(text=MEASURE)))) + 
    geom_bar(stat = 'summary', fun = 'mean') + 
    geom_errorbar(stat = "summary", fun.data = "mean_se", width = 0.2) +
    ylim(-10, 10) + 
    ylab(MEASURE) + theme_minimal() + 
    theme(legend.position="bottom")
  
  savename <- paste0("6_barplot_check_order_", MEASURE, ".png")
  ggsave(file.path(save_path, savename), width = 5, height=5)
  
  return(p)
}



# bar_graph_by_condition <- function(DATA, MEASURE, CONDITION){
#   p <- DATA %>% ggplot(aes(x = as.factor(stim), y = eval(parse(text=MEASURE)), fill = eval(parse(text = CONDITION)))) +
#     geom_bar(stat = 'summary', fun = 'mean') +
#     geom_errorbar(stat = "summary", fun.data = "mean_se", width = 0.2) +
#     # scale_fill_manual(values = c("#E69F00", "#56B4E9", "#999999"), name = NULL) +
#     ylab(MEASURE) + 
#     xlab("stimuli") +
#     theme_minimal() +
#     theme(axis.text= element_text(size = fontsize),
#           axis.title = element_text(size = fontsize* 1.5))
#   
#   # save
#   savename <- paste0("3_barplot_stimuli_", MEASURE, "_BY_",CONDITION, ".png")
#   ggsave(file.path(save_path, savename), width = 10, height=5)
#   
#   #+ 
#   # theme(legend.position="None")
#   
#   return(p)
# }


# plot_bar_compare_all <- function(DATA_MOVIE, DATA_IMAGE, MEASURE, Y_MIN, Y_MAX){
#   p1 <- bar_graph_basic(DATA = DATA_MOVIE, MEASURE = MEASURE) + 
#     theme(legend.position="None") + 
#     ylim(Y_MIN, Y_MAX) + 
#     ggtitle('Movie') + 
#     geom_hline(aes(yintercept = DATA_MOVIE %>% pull(MEASURE) %>% mean(), color= 'red', linetype = "dashed"))
#   
#   p2 <- bar_graph_basic(DATA = DATA_IMAGE, MEASURE = MEASURE) + 
#     theme(legend.position="None") + 
#     ylim(Y_MIN, Y_MAX) + 
#     ggtitle('Image') + 
#     geom_hline(aes(yintercept = DATA_IMAGE %>% pull(MEASURE) %>% mean(), color= 'red', linetype = "dashed"))
#   
#   a <- grid.arrange(p1, p2, ncol = 2)
#   
#   savename <- paste0('3_compare_', MEASURE, '.png')
#   ggsave(file.path(save_path, savename), a, width = 10, height=5)  
#   
#   return(a) 
# }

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

get_corr_stats <- function(DATA, MEASURE_1, MEASURE_2){
  
  test_rlt <- cor.test(x = DATA %>% pull(MEASURE_1), 
                       y = DATA %>% pull(MEASURE_2))
  p_val <- test_rlt$p.value
  p_val <- check_sig(p_val)
  corr_coef <- round(test_rlt$estimate, 2)
  # stats <- paste0('p ', p_val, '\n(r=', corr_coef, ')') # two lines
  stats <- paste0('r = ', corr_coef, ' ', p_val) # single line
  
  return(stats)
}

