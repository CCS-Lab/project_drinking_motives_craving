# Codes to conduct ISRSA
import numpy as np
from scipy.stats import pearsonr, spearmanr
import random
from function_compute_similarity import compute_similarity_matrix_NN, compute_similarity_matrix_ANNAK, compute_similarity_matrix_CORR, compute_cosine_similarity, compute_similarity_matrix_DISTANCE, compute_jaccard_similarity

from sklearn.utils import check_random_state
random_state = 2024
random_state = check_random_state(random_state)

def flatten_rmna(MAT):
    flat_MAT = MAT.flatten() 
    non_nan_mask = ~np.isnan(flat_MAT)
    flat_MAT_non_nan = flat_MAT[non_nan_mask]
    return(flat_MAT_non_nan)

def extract_upper_tri(arr): 
    # arr = beta_matrix_dict['drinking_alcohol']
    upper_triangle = arr.copy()
    upper_triangle[np.tril_indices_from(upper_triangle)] = np.nan

    return(upper_triangle)
    
# def get_correlation(DATA1, DATA2): 
#     # DATA1, DATA2 should be (N, N) 

#     # flatten DATA1
#     flat_DATA1 = DATA1.flatten() 
#     non_zero_mask = flat_DATA1 != 0
#     flat_DATA1_non_zero = flat_DATA1[non_zero_mask]

#     # flatten DATA2
#     flat_DATA2 = DATA2.flatten() 
#     non_zero_mask = flat_DATA2 != 0
#     flat_DATA2_non_zero = flat_DATA2[non_zero_mask]

#     coef, pval = spearmanr(flat_DATA1_non_zero, flat_DATA2_non_zero)
#     return(coef) 

def compute_correlation(sim_i, sim_j):
    sim_i_tri = extract_upper_tri(sim_i)
    sim_j_tri = extract_upper_tri(sim_j)
    flat_i = flatten_rmna(sim_i_tri)
    flat_j = flatten_rmna(sim_j_tri)
    
    if len(flat_i) < len(flat_j):
        min_MAT = sim_i_tri
        MAT = sim_j_tri
        flat_j = match_to_min(MAT, min_MAT)
    elif len(flat_i) > len(flat_j):
        min_MAT = sim_j_tri
        MAT = sim_i_tri
        flat_i = match_to_min(MAT, min_MAT)
    coef, _ = spearmanr(flat_i, flat_j)
    
    return(coef)

def _calc_pvalue(all_p, stat, tail):
    """Calculates p value based on distribution of correlations
    This function is called by the permutation functions
        all_p: list of correlation values from permutation
        stat: actual value being tested, i.e., stats['correlation'] or stats['mean']
        tail: (int) either 2 or 1 for two-tailed p-value or one-tailed
    """

    denom = float(len(all_p)) + 1
    if tail == 1:
        numer = np.sum(all_p >= stat) + 1 if stat >= 0 else np.sum(all_p <= stat) + 1
    elif tail == 2:
        numer = np.sum(np.abs(all_p) >= np.abs(stat)) + 1
    else:
        raise ValueError("tail must be either 1 or 2")
    return numer / denom

def ISRSA_permutation_test(shared_data, node, subj_list, NEURAL_DATA_node, BEHAV_CORR, N_PERMUTE, SH_behav, BEHAV, similarity_function):
    print(f'processing node {node}...')
    r_corr = shared_data['r_corr']
    permuted_r_corr = shared_data['permuted_r_corr']
    p_corr = shared_data['p_corr']
    
    #### Get correlation coefficient between neural and behavioral similarity matries ####
    # NN 
    r_corr[node] = compute_correlation(NEURAL_DATA_node, BEHAV_CORR)
    
    #### Non-parametric permutation testing for the correlation coefficient ####
    node_permuted_r_corr = []
    neural_sim_matrix = NEURAL_DATA_node
    n_subj = len(subj_list)
    for n in range(N_PERMUTE):
        if similarity_function == compute_cosine_similarity: 
            # SH_behav should be dataframe
            SH_cols = list(SH_behav.columns)
            random.shuffle(SH_cols)
            SH_behav.columns = SH_cols # re-assign the shuffled subject name 

            SH_embedding_sim = np.zeros((n_subj, n_subj))
            
            for s1, sub1 in enumerate(subj_list):
                for s2, sub2 in enumerate(subj_list[s1 + 1:], start = s1 + 1): # Start from si to avoid redundant pairs        
                    sim = compute_cosine_similarity(SH_behav[sub1], SH_behav[sub2])
                    SH_embedding_sim[s1, s2] = sim
                    
            ### get r value with the shuffled data     
            behav_SH_sim_matrix = SH_embedding_sim
            
        elif similarity_function == compute_similarity_matrix_CORR: 
            # SH_behav should be dictionary
            df_SH_dict = SH_behav.copy()
            
            # Shuffle the subject IDs
            unique_ids = list(df_SH_dict.keys())
            shuffled_ids = np.random.permutation(unique_ids)
            
            # Create a mapping dictionary from original IDs to shuffled IDs
            id_mapping = dict(zip(unique_ids, shuffled_ids))
            
            # Map the shuffled IDs back to the dictionary
            df_SH_shuffled_dict = {id_mapping[subjID]: df_SH_dict[subjID] for subjID in df_SH_dict}
            behav_SH_sim_matrix = compute_similarity_matrix_CORR(subj_list, BEHAV, df_SH_shuffled_dict)

        elif similarity_function == compute_similarity_matrix_DISTANCE: 
            # SH_behav should be dictionary
            if BEHAV == 'craving': 
                N_BEHAV_RSP = 20
            elif BEHAV == 'self_ref': 
                N_BEHAV_RSP = 10
                
            df_SH_dict = SH_behav.copy()
            
            # Shuffle the subject IDs
            unique_ids = list(df_SH_dict.keys())
            shuffled_ids = np.random.permutation(unique_ids)
            
            # Create a mapping dictionary from original IDs to shuffled IDs
            id_mapping = dict(zip(unique_ids, shuffled_ids))
            
            # Map the shuffled IDs back to the dictionary
            df_SH_shuffled_dict = {id_mapping[subjID]: df_SH_dict[subjID] for subjID in df_SH_dict}
            behav_SH_sim_matrix = compute_similarity_matrix_DISTANCE(subj_list, BEHAV, N_BEHAV_RSP, df_SH_shuffled_dict)
            
        elif similarity_function == compute_jaccard_similarity: 
            # SH_behav should be dictionary
            df_SH_dict = SH_behav.copy()
            
            # Shuffle the subject IDs
            unique_ids = list(df_SH_dict.keys())
            shuffled_ids = np.random.permutation(unique_ids)
            
            # Create a mapping dictionary from original IDs to shuffled IDs
            id_mapping = dict(zip(unique_ids, shuffled_ids))
            
            # Map the shuffled IDs back to the dictionary
            df_SH_shuffled_dict = {id_mapping[subjID]: df_SH_dict[subjID] for subjID in df_SH_dict}
            behav_SH_sim_matrix = compute_jaccard_similarity(subj_list, df_SH_shuffled_dict)

        elif similarity_function == compute_similarity_matrix_NN: 
            # SH_behav should be list
            random_state.shuffle(SH_behav)
            behav_SH_sim_matrix = compute_similarity_matrix_NN(subj_list, SH_behav)
            
        elif similarity_function == compute_similarity_matrix_ANNAK: 
            # SH_behav should be list
            random_state.shuffle(SH_behav)
            behav_SH_sim_matrix = compute_similarity_matrix_ANNAK(subj_list, SH_behav)
        
        coef_corr = compute_correlation(neural_sim_matrix, behav_SH_sim_matrix)
        node_permuted_r_corr.append(coef_corr)
        
    permuted_r_corr[node] = node_permuted_r_corr
    p_corr[node] = _calc_pvalue(permuted_r_corr[node], r_corr[node], tail = 2)
    
    shared_data[node] = (r_corr[node], permuted_r_corr[node],  p_corr[node])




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
