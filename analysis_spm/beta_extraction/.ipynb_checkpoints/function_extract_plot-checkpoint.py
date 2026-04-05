import os 
import numpy as np
import pandas as pd

import matplotlib.pyplot as plt
import seaborn as sns
import matplotlib.colors as mcolors

from scipy.stats import pearsonr, spearmanr
from scipy.stats import ttest_ind

import nibabel as nib
from nilearn.image import resample_img


def extract_dot_product(first_lev_path, mask_img): 
    beta_img = nib.load(first_lev_path)
    beta_data = beta_img.get_fdata()

    # resample mask img 
    target_shape = beta_data.shape
    resampled_mask_img = resample_img(mask_img, target_affine=beta_img.affine, target_shape=target_shape, interpolation = 'nearest')
    resampled_mask_data = resampled_mask_img.get_fdata() 
    if target_shape != resampled_mask_img.shape: 
        print('CHECK resampling!!')

    # Get dot product 
    dot_product = np.sum(resampled_mask_data * beta_data, axis=(0, 1, 2))

    return(dot_product)

###################################################################################
# Plot
###################################################################################

C_high = '#bf500b'
C_low = '#1c4999'
FONTSIZE = 18

def extract_colors_from_colormap(num_colors, cmap_name='coolwarm'):
    cmap = plt.get_cmap(cmap_name)
    colors = cmap(np.linspace(0, 1, num_colors))
    # Convert RGBA to hexadecimal
    hex_colors = [mcolors.rgb2hex(color) for color in colors]
    return hex_colors
# Get a list of 30 colors from the 'viridis' colormap


def plot_groupwise(df_NCS_movie_ALC, ALC_CRIT, ALC_THRE, TITLE):
    # Filter movie columns and calculate the average
    mov_col = [col for col in df_NCS_movie_ALC.columns if col.startswith('movie_order')]
    NCS_average = pd.DataFrame({
        'subjID': df_NCS_movie_ALC['subjID'], 
        'NCS_mean': df_NCS_movie_ALC[mov_col].mean(axis=1, skipna = True), 
        ALC_CRIT: df_NCS_movie_ALC[ALC_CRIT]
    })

    # Calculate median of ALC_CRIT and split into risk groups
    low_risk_df = NCS_average[NCS_average[ALC_CRIT] <= ALC_THRE]
    high_risk_df = NCS_average[NCS_average[ALC_CRIT] > ALC_THRE]

    # Calculate averages for each group
    low_risk_average = low_risk_df['NCS_mean'].mean()
    high_risk_average = high_risk_df['NCS_mean'].mean()

    # Perform t-test
    t_stat, p_val = ttest_ind(low_risk_df['NCS_mean'], high_risk_df['NCS_mean'])

    # Plotting
    fig, ax = plt.subplots(figsize=(8, 6))
    bar_positions = [0, 1]
    bars = ax.bar(bar_positions, [low_risk_average, high_risk_average], color=[C_low, C_high])

    # Plot individual points
    ax.scatter(np.zeros(len(low_risk_df)), low_risk_df['NCS_mean'], color='grey', alpha=0.5)
    ax.scatter(np.ones(len(high_risk_df)), high_risk_df['NCS_mean'], color='grey', alpha=0.5)

    # Annotate significance if p-value < 0.05
    if p_val < 0.05:
        max_height = max(max(low_risk_df['NCS_mean']), max(high_risk_df['NCS_mean'])) * 1.1  # 10% higher than max point
        # Draw significance bar with vertical lines at each bar
        ax.plot([bar_positions[0], bar_positions[0], bar_positions[1], bar_positions[1]], 
                [max_height, max_height + 0.2, max_height + 0.2, max_height], lw=2, c='black')
        ax.text(0.5, max_height + 0.25, f'p={p_val:.3f}', ha='center', va='bottom', color='black', fontsize=FONTSIZE)

    ax.set_ylabel('Average of Means', fontsize=FONTSIZE)
    ax.set_title(TITLE, fontweight='bold', fontsize=FONTSIZE)
    ax.set_xticks(bar_positions)
    ax.set_xticklabels(['Low-severity', 'High-severity'], fontsize=FONTSIZE)
    ax.set_ylim(-3, 3)

    plt.show()


import scipy.stats as stats
FONTSIZE = 18
def annotate_if_significant(ax, x1, x2, p_value, max_y):
    height = max_y * 0.9
    if p_value < 0.05:
        ax.plot([x1, x1, x2, x2], [max_y + height, max_y + 2*height, max_y + 2*height, max_y + height], lw=2, c='black')
        ax.text((x1+x2)*0.5, max_y + 2.5*height, f'p={p_value:.3f}', ha='center', va='bottom', color='black')
        # ax.text((x1+x2)*0.5, max_y + 2.5*height, '*', ha='center', va='bottom', color='black', fontsize = FONTSIZE, fontweight = 'bold')




###################################################################################
# # 2 x 2 
# * low-risk: low craving & high craving
# * high-risk: low craving & high craving
###################################################################################

def draw_2by2_bar(df_within_low_high, BEHAV_CRIT, ALC_CRIT, ALC_THRE, TITLE):
    # median_pc1_aud = df_within_low_high['PC1_AUD'].median()
    low_risk_df = df_within_low_high[df_within_low_high[ALC_CRIT] <= ALC_THRE]
    high_risk_df = df_within_low_high[df_within_low_high[ALC_CRIT] > ALC_THRE]
    
    # Redrawing the plot with the specified colors and including dots and lines for each subject
    fig, ax = plt.subplots(figsize=(12, 6))
    
    # Calculate mean values for the bars
    mean_low_risk_low = low_risk_df['low_mean'].mean()
    mean_low_risk_high = low_risk_df['high_mean'].mean()
    mean_high_risk_low = high_risk_df['low_mean'].mean()
    mean_high_risk_high = high_risk_df['high_mean'].mean()
    
    t_stat_low_risk_low_vs_high_risk_low, p_val_low_risk_low_vs_high_risk_low = stats.ttest_ind(low_risk_df['low_mean'], high_risk_df['low_mean'])
    t_stat_low_risk_high_vs_high_risk_high, p_val_low_risk_high_vs_high_risk_high = stats.ttest_ind(low_risk_df['high_mean'], high_risk_df['high_mean'])
    t_stat_low_risk_low_vs_low_risk_high, p_val_low_risk_low_vs_low_risk_high = stats.ttest_ind(low_risk_df['low_mean'], low_risk_df['high_mean'])
    t_stat_high_risk_low_vs_high_risk_high, p_val_high_risk_low_vs_high_risk_high = stats.ttest_ind(high_risk_df['low_mean'], high_risk_df['high_mean'])
    
    
    # Bar plot for the mean values of low_mean and high_mean in low-risk and high-risk groups
    ax.bar(f'Low-severity\nLow {BEHAV_CRIT} movies', mean_low_risk_low, color=C_low, label='Low-Risk Low Mean')
    ax.bar(f'Low-severity\nHigh {BEHAV_CRIT} movies', mean_low_risk_high, color=C_low, label='Low-Risk High Mean')
    ax.bar(f'High-severity\nLow {BEHAV_CRIT} movies', mean_high_risk_low, color=C_high, label='High-Risk Low Mean')
    ax.bar(f'High-severity\nHigh {BEHAV_CRIT} movies', mean_high_risk_high, color=C_high, label='High-Risk High Mean')
    
    # Plotting dots and lines for each subject within their groups
    for _, row in low_risk_df.iterrows():
        ax.plot([f'Low-severity\nLow {BEHAV_CRIT} movies', f'Low-severity\nHigh {BEHAV_CRIT} movies'], [row['low_mean'], row['high_mean']], 'o-', 
                color='grey', alpha = 0.4)
    for _, row in high_risk_df.iterrows():
        ax.plot([f'High-severity\nLow {BEHAV_CRIT} movies', f'High-severity\nHigh {BEHAV_CRIT} movies'], [row['low_mean'], row['high_mean']], 'o-', 
                color='grey', alpha = 0.4)
    
    # Annotating significant comparisons
    max_y = max(mean_low_risk_low, mean_low_risk_high, mean_high_risk_low, mean_high_risk_high)
    annotate_if_significant(ax, 0, 1, p_val_low_risk_low_vs_low_risk_high, max_y)  # Low-risk low vs. low-risk high
    annotate_if_significant(ax, 2, 3, p_val_high_risk_low_vs_high_risk_high, max_y)  # High-risk low vs. high-risk high
    annotate_if_significant(ax, 0, 2, p_val_low_risk_low_vs_high_risk_low, max_y)  # Low-risk low vs. high-risk low
    annotate_if_significant(ax, 1, 3, p_val_low_risk_high_vs_high_risk_high, max_y)  # Low-risk high vs. high-risk high
    

    ax.set_ylabel('Mean Values', fontsize = FONTSIZE)
    ax.set_xticklabels(ax.get_xticklabels(), fontsize=FONTSIZE-3)
    ax.set_title(TITLE, fontsize = FONTSIZE, fontweight = 'bold')
    # ax.legend()
    
    plt.show()

def draw_total_BEHAV(df_within_low_high, BEHAV_CRIT, C_low='#1c4999', C_high='#bf500b', FONTSIZE=15):
    # Adjusting the plot according to the new requirements
    
    # Calculating the mean of low_mean and high_mean for bar plot
    mean_low = df_within_low_high['low_mean'].mean()
    mean_high = df_within_low_high['high_mean'].mean()
    
    # Creating the plot
    fig, ax = plt.subplots(figsize=(8, 6))
    
    # Adding dots and linking lines for each subject
    for _, row in df_within_low_high.iterrows():
        ax.plot([f'Low-{BEHAV_CRIT}', f'High-{BEHAV_CRIT}'], [row['low_mean'], row['high_mean']], 'o-', label=f"{row['subjID']}", 
                color = 'grey', alpha = 0.4)
    
    # Bar plot for the mean values of low_mean and high_mean
    ax.bar(f'Low-{BEHAV_CRIT}', mean_low, color=C_low, label='Mean Low Mean')
    ax.bar(f'High-{BEHAV_CRIT}', mean_high, color=C_high, label='Mean High Mean')
    
    # Conduct t-test between low_mean and high_mean
    t_stat, p_val = stats.ttest_ind(df_within_low_high['low_mean'], df_within_low_high['high_mean'])
    
    # Annotate significance if p-value < 0.05
    if p_val < 0.05:
        max_height = max(mean_low, mean_high)
        height = max_height * 0.1
        ax.plot([f'Low-{BEHAV_CRIT}', f'High-{BEHAV_CRIT}'], [max_height + height, max_height + height], lw=1.5, c='black')
        ax.text((0.5), max_height + 2 * height, f'p={p_val:.3f}', ha='center', va='bottom', color='black', fontsize=FONTSIZE)

    ax.set_ylabel('Mean Values', fontsize=FONTSIZE)
    ax.set_title(f'Comparison of Low and High {BEHAV_CRIT}', fontsize=FONTSIZE, fontweight='bold')
    
    # Remove legend if not needed
    # ax.legend(title="Subject IDs")
    
    plt.show()


def draw_2x2_plot(df_NCS_movie_AUD, df_response, ALC_CRIT, ALC_THRE, subj_list_sorted_AUD, BEHAV_CRIT, TITLE):
    
    df_within_low_high = pd.DataFrame()
    for si, subj in enumerate(subj_list_sorted_AUD):
        df_response_subj = df_response[df_response['subjID'] == subj].reset_index(drop = True)
        df_NCS_movie_subj = df_NCS_movie_AUD[df_NCS_movie_AUD['subjID'] == subj].reset_index(drop = True)
        
        BEHAV_MED = np.median(df_response_subj[BEHAV_CRIT])
        df_low = df_response_subj[df_response_subj[BEHAV_CRIT] <= BEHAV_MED]
        df_high = df_response_subj[df_response_subj[BEHAV_CRIT] > BEHAV_MED]
        
        low_movie_order = [f'movie_order_{i}' for i in list(df_low['movie_order'])]
        high_movie_order = [f'movie_order_{i}' for i in list(df_high['movie_order'])]
        
        df_NCS_low_subj = df_NCS_movie_subj[low_movie_order]
        df_NCS_high_subj = df_NCS_movie_subj[high_movie_order]
        
        low_NCS_mean = df_NCS_low_subj.mean(axis = 1).values[0]
        high_NCS_mean = df_NCS_high_subj.mean(axis = 1).values[0]
    
        df_within_low_high.loc[si, 'subjID'] = subj
        df_within_low_high.loc[si, 'low_mean'] = low_NCS_mean
        df_within_low_high.loc[si, 'high_mean'] = high_NCS_mean
        df_within_low_high.loc[si, ALC_CRIT] = np.unique(df_response_subj[ALC_CRIT])[0]
    draw_2by2_bar(df_within_low_high, BEHAV_CRIT, ALC_CRIT, ALC_THRE, TITLE)
    draw_total_BEHAV(df_within_low_high, BEHAV_CRIT)



###################################################################################
# Check correlation
###################################################################################
# BEHAV = 'self_ref'


def draw_linegraph(df_response,df_NCS_movie_AUD, BEHAV, subj_list_sorted, TITLE):
    colors = extract_colors_from_colormap(len(subj_list_sorted), 'coolwarm')
    
    FONTSIZE = 15
    corr_list = []
    pval_list = []
    for si, subj in enumerate(subj_list_sorted): 
        response_subj = df_response[df_response['subjID'] == subj]
        response_subj = response_subj.sort_values('movie_order').reset_index(drop = True)
        df_response_subj = response_subj[['movie_order', BEHAV]]
        beta_subj = df_NCS_movie_AUD[df_NCS_movie_AUD['subjID'] == subj]
        beta_movie_order = pd.melt(beta_subj, id_vars=['subjID'], value_vars=[col for col in beta_subj.columns if col.startswith('movie_order_')],
                                   var_name='movie_order', value_name='beta')[['movie_order', 'beta']]
        beta_movie_order['movie_order'] = [int(i.replace('movie_order_', '')) for i in beta_movie_order['movie_order']]
        df_plot_subj = pd.merge(df_response_subj, beta_movie_order, on = 'movie_order', how = 'outer')
        
        corr_coef, pval = spearmanr(df_plot_subj.dropna()[BEHAV], df_plot_subj.dropna()['beta'])
        corr_list.append(corr_coef)
        pval_list.append(pval)

        # sns.regplot(x='behav_zscored', y='beta_zscored', data=df_plot_subj, color=colors[si], 
        #                     scatter_kws={'alpha': 0}, # making points invisible
        #                     line_kws={'alpha': 0.5}, # make lines transparent
        #                     ci=None # making errorbar invisible
        #                    )
        
        # sns.regplot(x=BEHAV, y='beta_zscored', data=df_plot_subj, color=colors[si], 
        #                     scatter_kws={'alpha': 0}, # making points invisible
        #                     line_kws={'alpha': 0.5}, # make lines transparent
        #                     ci=None # making errorbar invisible
        #                    )
    
        sns.regplot(x=BEHAV, y='beta', data=df_plot_subj, color=colors[si], 
                            scatter_kws={'alpha': 0}, # making points invisible
                            line_kws={'alpha': 0.5}, # make lines transparent
                            ci=None # making errorbar invisible
                           )
    plt.title(TITLE, fontsize = FONTSIZE, fontweight = 'bold')
    plt.xlabel(f'{BEHAV} response' , fontsize = FONTSIZE)
    plt.ylabel('NCS activation for each movie', fontsize = FONTSIZE) 
    mean_corr = np.mean(corr_list)
    std_corr = np.std(corr_list)
    std_err_corr = np.std(corr_list) / np.sqrt(len(corr_list))
    
    plt.annotate(f'Mean corr = {mean_corr:.2f} (sd = {std_corr:.2f})', 
                        xy=(0.05, 1), xytext=(5, -10),
                        xycoords='axes fraction', textcoords='offset points', ha='left', va='top',
                        fontsize=FONTSIZE - 3)
    plt.show()

    return(corr_list, pval_list)


def draw_linegraph_zscored(df_response, df_NCS_movie_AUD, BEHAV, subj_list_sorted, TITLE):
    colors = extract_colors_from_colormap(len(subj_list_sorted), 'coolwarm')

    FONTSIZE = 15
    corr_list = []
    pval_list = []
    for si, subj in enumerate(subj_list_sorted): 
        response_subj = df_response[df_response['subjID'] == subj]
        response_subj = response_subj.sort_values('movie_order').reset_index(drop = True)
        df_response_subj = response_subj[['movie_order', BEHAV]]

        beta_subj = df_NCS_movie_AUD[df_NCS_movie_AUD['subjID'] == subj]
        beta_movie_order = pd.melt(beta_subj, id_vars=['subjID'], value_vars=[col for col in beta_subj.columns if col.startswith('movie_order_')],
                                   var_name='movie_order', value_name='beta')[['movie_order', 'beta']]
        beta_movie_order['movie_order'] = [int(i.replace('movie_order_', '')) for i in beta_movie_order['movie_order']]
        df_plot_subj = pd.merge(df_response_subj, beta_movie_order, on = 'movie_order', how = 'outer')

        df_plot_subj['behav_zscored'] = (df_plot_subj[BEHAV] - df_plot_subj[BEHAV].mean()) / df_plot_subj[BEHAV].std()
        df_plot_subj['beta_zscored'] = (df_plot_subj['beta'] - df_plot_subj['beta'].mean()) / df_plot_subj['beta'].std()
        
        corr_coef, pval = spearmanr(df_plot_subj.dropna()['behav_zscored'], df_plot_subj.dropna()['beta_zscored'])
        corr_list.append(corr_coef)
        pval_list.append(pval)

        sns.regplot(x='behav_zscored', y='beta_zscored', data=df_plot_subj, color=colors[si], 
                            scatter_kws={'alpha': 0}, # making points invisible
                            line_kws={'alpha': 0.5}, # make lines transparent
                            ci=None # making errorbar invisible
                           )
        
        # sns.regplot(x=BEHAV, y='beta_zscored', data=df_plot_subj, color=colors[si], 
        #                     scatter_kws={'alpha': 0}, # making points invisible
        #                     line_kws={'alpha': 0.5}, # make lines transparent
        #                     ci=None # making errorbar invisible
        #                    )
    
        # sns.regplot(x=BEHAV, y='beta', data=df_plot_subj, color=colors[si], 
        #                     scatter_kws={'alpha': 0}, # making points invisible
        #                     line_kws={'alpha': 0.5}, # make lines transparent
        #                     ci=None # making errorbar invisible
        #                    )
    plt.title('movie-watching blocks', fontsize = FONTSIZE, fontweight = 'bold')
    plt.xlabel(f'{BEHAV} response (z-scored)' , fontsize = FONTSIZE)
    plt.ylabel('NCS activation for each movie (z-scored)', fontsize = FONTSIZE) 
    mean_corr = np.mean(corr_list)
    std_corr = np.std(corr_list)
    std_err_corr = np.std(corr_list) / np.sqrt(len(corr_list))
    
    plt.annotate(f'Mean corr = {mean_corr:.2f} (sd = {std_corr:.2f})', 
                        xy=(0.05, 1), xytext=(5, -10),
                        xycoords='axes fraction', textcoords='offset points', ha='left', va='top',
                        fontsize=FONTSIZE - 3)
    plt.show()

    # return(corr_list, pval_list)

def draw_scatterplot(df_AUD_sorted, BEHAV_corr, ALC_CRIT, subj_list_sorted_AUD, TITLE): 
    FONTSIZE = 15
    df_AUD_sorted_cleaned = df_AUD_sorted[df_AUD_sorted['subjID'].isin(subj_list_sorted_AUD)]
    plt.scatter(df_AUD_sorted_cleaned[ALC_CRIT], BEHAV_corr)
    corr_coef, pval = pearsonr(df_AUD_sorted_cleaned[ALC_CRIT], BEHAV_corr)
    
    plt.annotate(f'Mean corr = {corr_coef:.2f} (p = {pval:.2f})', 
                        xy=(0.05, 1), xytext=(5, -10),
                        xycoords='axes fraction', textcoords='offset points', ha='left', va='top',
                        fontsize=FONTSIZE - 3)
    
    plt.title(TITLE, fontweight = 'bold', fontsize = FONTSIZE) 
    plt.ylabel('correlation coefficient', fontsize = FONTSIZE) 
    plt.xlabel(f'addiction severity ({ALC_CRIT})', fontsize = FONTSIZE) 
    plt.show()
    # spearmanr(craving_corr, df_pca_sorted['PC1_AUD'])