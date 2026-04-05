

plot_histogram <- function(DATA, MEASURE, CUTOFF=NA){
  p <- DATA %>% ggplot(aes(x=eval(parse(text = MEASURE)))) + 
    geom_histogram(binwidth = 3, 
                   color = 'black', 
                   fill = 'snow3') +
    theme_classic() + 
    xlab(MEASURE) + 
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
  savename <- paste0("1_scatter_", MEASURE_1, "-", MEASURE_2, ".png")
  ggsave(file.path(save_path, savename), width = 5, height=5.5)
  
  return(p)
}




plot_barplot <- function(DATA, MEASURE, YLABEL, YMAX, ALPHA = 0.05){
  DATA <- DATA %>% 
    mutate(type = ifelse(type == 'movie', 'video', 'image'))%>%
    mutate(across(all_of(MEASURE), scale)) %>%  # Standardize MEASURE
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
  p <- DATA %>% ggbarplot(x = 'type', y = MEASURE, fill = 'type', add = "mean_se") + 
    scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
    theme_classic() +
    ylab(YLABEL) +
    xlab('') + 
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize * 1.5, face = 'bold'),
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
      annotate("segment", x = 1, xend = 2, y = line_y, yend = line_y, size = 0.5) + 
      annotate("text", x = 1.5, y = asterisk_y, label = "*", size = 8, fontface = 'bold')  
  }
  
  # save
  # savename <- paste0("3_1_barplot_byTYPE_", MEASURE, ".png")
  # ggsave(file.path(save_path, savename), width = 5, height=5)
  
  return(p)
}

plot_barplot_diff <- function(DATA, MEASURE){
  my_comparisons <- list(c("high-risk", "low-risk"))
  
  DATA <- DATA %>% select(subjID, alc_group, type, MEASURE) %>% 
    pivot_wider(names_from = type, values_from = MEASURE) %>% 
    mutate(diff = movie - image) %>%
    select(alc_group, diff)
  
  label_y_val <- ceiling(max(DATA %>% pull(diff))) * 0.8
  
  p <- DATA %>% ggbarplot(x = 'alc_group', y = 'diff', fill = 'alc_group', add = "mean_se") + 
    scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
    stat_compare_means(comparisons = my_comparisons, label = 'p.signif', method = "t.test", label.y = label_y_val, size = fontsize*0.25) +
    
    # stat_compare_means(aes(group = alc_group),  label = 'p.format', method = "t.test", label.y = label_y_val, size = fontsize*0.25) +
    theme_classic() +
    ylab(sprintf('%s (mov - img)', str_replace(MEASURE, '_mean', ''))) +
    xlab('') + 
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.3),
          legend.position = "none")
  
  # # save
  # savename <- paste0("4_barplot_compareDIFF_", MEASURE, ".png")
  # ggsave(file.path(save_path, savename), width = 5, height=5)
  
  return(p)
}

# 3_
bar_graph_basic <- function(DATA, MEASURE){
  p <- DATA %>% ggplot(aes(x = stim, y = eval(parse(text=MEASURE)))) + 
    geom_bar(stat = 'summary', fun = 'mean') + 
    geom_errorbar(stat = "summary", fun.data = "mean_se", width = 0.2) + 
    ylab(MEASURE) + theme_minimal() + 
    theme(legend.position="bottom")
  
  return(p)
}

plot_bar_w_scatter <- function(DATA, MEASURE, Y_MIN, Y_MAX){
  p <- DATA %>% ggplot(aes(x=stim, y=eval(parse(text=MEASURE)))) + 
    geom_bar(stat = "summary",  position = "dodge", fun = 'mean') + 
    stat_summary(fun.data = mean_se, geom = "errorbar", width = 0.5) + 
    geom_dotplot(binaxis = 'y', stackdir= 'center', binwidth = 0.4, aes(fill = alc_group), color= 'black') + 
    scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
    theme_minimal() +
    ylim(Y_MIN, Y_MAX) + 
    ylab(MEASURE) + 
    xlab('stimuli') +
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          title = element_text(size = fontsize *1.5),
          legend.title=element_blank()
          )
  
  # save
  savename <- paste0("3_barplot_w_scatter_", MEASURE, ".png")
  ggsave(file.path(save_path, savename), width = 8, height=4)

  return(p)
}

plot_bar_w_scatter_by_group <- function(DATA, MEASURE, Y_MIN, Y_MAX){
  p <- DATA %>% ggplot(aes(x=stim, y=eval(parse(text=MEASURE)))) + 
    geom_bar(stat = "summary",  position = position_dodge(), fun = 'mean', aes(fill = alc_group)) + 
    stat_summary(fun.data = mean_se, geom = "errorbar", width = 0.5, aes(color = alc_group), position = position_dodge(width=1)) + 
    # geom_dotplot(binaxis = 'y', stackdir= 'center', binwidth = 0.4, aes(fill = alc_group), color= 'black', position = position_dodge(width=1)) + 
    scale_fill_manual(values = c(c_palette[1], c_palette[2])) + 
    scale_color_manual(values = c('black', 'black')) + 
    theme_minimal() +
    ylim(Y_MIN, Y_MAX) + 
    ylab(MEASURE) + 
    xlab('stimuli') +
    # ggtitle(TYPE) + 
    theme(axis.text= element_text(size = fontsize),
          axis.title = element_text(size = fontsize* 1.5),
          title = element_text(size = fontsize *1.5),
          legend.title=element_blank()
    )
  
  # save
  savename <- paste0("3_barplot_w_scatter_by_group_", MEASURE, ".png")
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
    stat_compare_means(aes(group = interaction(alc_group, type), label = sprintf("p = %5.4f", as.numeric(..p.format..))), method = "t.test", label.y = c(y_loc_each), size = fontsize*0.25) +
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
  
  # compare within each group 
  val_movie <- df_concat %>% filter(type == "movie") %>% pull(MEASURE)
  val_image <- df_concat %>% filter(type == "image") %>% pull(MEASURE)
  val_high <- df_concat %>% filter(alc_group == "high-risk")
  val_high_movie <- val_high %>% filter(type == 'movie') %>% pull(MEASURE)
  val_high_image <- val_high %>% filter(type == 'image') %>% pull(MEASURE)
  val_low <- df_concat %>% filter(alc_group == "low-risk")
  val_low_movie <- val_low %>% filter(type == 'movie') %>% pull(MEASURE)
  val_low_image <- val_low %>% filter(type == 'image') %>% pull(MEASURE)
  
  rlt <- t.test(val_image, val_movie)
  rlt_high <- t.test(val_high_image, val_high_movie)
  rlt_low <- t.test(val_low_image, val_low_movie)
  
  df_rlt <- data.frame(row.names = c("total", "high-risk", "low-risk"))
  df_rlt['total', 'image'] <- round(rlt_low$estimate['mean of x'], 4)
  df_rlt['total', 'movie'] <- round(rlt_low$estimate['mean of y'], 4)
  df_rlt['total', 'pval'] <-  round(rlt$p.value, 4)
  
  df_rlt['high-risk', 'image'] <- round(rlt_high$estimate['mean of x'], 4)
  df_rlt['high-risk', 'movie'] <- round(rlt_high$estimate['mean of y'], 4)
  df_rlt['high-risk', 'pval'] <-  round(rlt_high$p.value, 4)
  
  df_rlt['low-risk', 'image'] <- round(rlt_low$estimate['mean of x'], 4)
  df_rlt['low-risk', 'movie'] <- round(rlt_low$estimate['mean of y'], 4)
  df_rlt['low-risk', 'pval'] <-  round(rlt_low$p.value, 4)
  
  df_rlt <- df_rlt %>% mutate(sig = ifelse(pval < 0.001, '**', 
                                           ifelse(pval < 0.05, '*', '')))
  print(df_rlt)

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

