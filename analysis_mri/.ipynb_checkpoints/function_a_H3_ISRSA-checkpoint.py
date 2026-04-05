import os
import glob
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
import json
from nilearn.plotting import plot_glass_brain, plot_stat_map, view_img, view_img_on_surf

from function_etc import get_nonzero_index, save_csv_to_nifti


def isrsa_get_significant_nodes(isrsa_rlt, rlt_filename, ROI, COL, ALPHA, save_dir, permute_path, figure_dir, TYPE, PLOT_PVAL = 1, SAVE_PVAL = 1): 
    ##### Get label info #####
    label_path = '/data2/project_alcohol_dtx/movie_watching_brain_mask/shen_2mm_268/shen_2mm_268_label.csv'
    label_info = pd.read_csv(label_path, index_col = 'ROI')
    df_label = label_info[['BA', 'Lobes', 'network']] 

    ##### extract ROIs with significant Beta #####
    if TYPE == 'regression': 
        BETA_COL = f'B_{COL}'
    if TYPE == 'correlation': 
        BETA_COL = f'r_{COL}'
        
    P_COL    = f'p_{COL}'
    corr_sig = isrsa_rlt[isrsa_rlt[P_COL] < ALPHA]
    corr_sig = corr_sig[[BETA_COL, P_COL]]
    
    corr_sig = pd.merge(corr_sig, df_label, left_index = True, right_index = True, how = 'inner')

    savename = rlt_filename.replace('.csv', f'_alp{ALPHA}_B-{COL}.csv')
    savepath = os.path.join(save_dir, savename)

    corr_sig.to_csv(savepath, index_label = 'ROI')
    print('[Extract ROIs with significant Beta]')

    print(f'- {len(corr_sig)} significant ROIS, \n=> data saved as {savepath}')
    
    ##### save significant results to nifti files #####
    rlt = corr_sig
    # ROI mask directory 
    mask_dir = '/data2/project_alcohol_dtx/movie_watching_brain_mask/shen_2mm_268/3mm_cleaned/'
    mask_list = os.listdir(mask_dir)
    mask_list = [i for i in mask_list if i.replace('.nii', '') in list(rlt.index)] # Get the masks that are significant! (Index of rlt dataframe)
    len(mask_list)
    mask_list.sort()

    # If number of ROIs in the results and the mask do not match, print error!
    if len(rlt) != len(mask_list):
        print('ERROR!!! - ROI numbers not matched')
    else: 
        print(f'- {len(mask_list)} masks in {mask_dir}')

    SAVEPATH = os.path.join(save_dir, savename.replace('.csv', '.nii.gz'))
    
    # convert csv to nifti file & save the nifti image 
    print()
    print('[convert csv to nifti file & save the nifti image]')
    corr_img = save_csv_to_nifti(rlt, BETA_COL, mask_dir, mask_list, SAVEPATH)
    
    ##### Check non-parametric p-val #####
    # Read results file 
    with open(permute_path, 'r') as f:
        permute_b_dict = json.load(f)
        
    # Get significant nodes' results
    sig_cols = list(corr_sig.index)
    corr_sig['roi_idx'] = [str(int(c.split('3mm_')[1].replace('_cleaned', ''))-1) for c in sig_cols] # roi_idx corresponds to dictionary's key
    corr_sig = corr_sig.sort_values(BETA_COL, ascending=False)
    sig_keys = list(corr_sig['roi_idx'])

    subset_permute_b_dict = {key: permute_b_dict[key] for key in permute_b_dict.keys() if key in sig_keys}
    
    if PLOT_PVAL == 1: 
        print()
        print('[plot non-parametric p-values from permutation test]')
        print(BETA_COL)

        for ki, key in enumerate(sig_keys):
            sig_col = corr_sig[corr_sig['roi_idx'] == key].index[0] # identify column for the actual beta coef
            corr = corr_sig.loc[sig_col, BETA_COL] # actual beta coef 
            roi_BA = corr_sig.loc[sig_col, 'BA']
            roi_lobe = corr_sig.loc[sig_col, 'Lobes']

            plt.hist(subset_permute_b_dict[key], bins = 20, color = 'grey') # plot permuted beta coef as histogram
            plt.vlines(x = corr, ymin = 0, ymax = 800, color = 'blue') # plot actual beta coef as vertical line 
            plt.title(f'{roi_BA} ({roi_lobe})', fontsize = 20)
            plt.ylabel('frequency', fontsize = 15)
            plt.xlabel('permutated ' + '\u03B2', fontsize = 15)
            if corr > 0: 
                plt.annotate('\u03B2' + f'={corr:.3f}', xy=(corr, 700), xytext=(corr*1.05, 700), fontsize= 20, color = 'blue')
            else: 
                plt.annotate('\u03B2' + f'={corr:.3f}', xy=(corr, 700), xytext=(corr*0.95, 700), fontsize= 20, color = 'blue')

            plt.gca().spines['top'].set_visible(False)  # Remove top spine
            plt.gca().spines['right'].set_visible(False)  # Remove right spine

            if SAVE_PVAL == 1: 
                fig_savename = savename.replace(ROI + '_', '').replace('.csv', f'_{roi_BA}_{roi_lobe}.png')
                fig_savepath = os.path.join(figure_dir, fig_savename)
                plt.savefig(fig_savepath, bbox_inches = 'tight')
                plt.show()
                plt.close()
                
    return(corr_sig, corr_img)