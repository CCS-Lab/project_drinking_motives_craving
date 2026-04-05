import os
import glob
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import pearsonr, spearmanr
from math import sqrt
from scipy.stats import rankdata
import pickle
import seaborn as sns
import itertools

########################## CHANGE ########################
ROI = 'shen_2mm_268_to_3mm'
input_prefix = 'a_7_0'
output_prefix = 'a_7_1'
N_PERMUTE = 5000

LAG = 2
wsize = 10
##########################################################



##########################################################
## Load data
##########################################################
# Call Subj_list
subj_list_dir = './subject_list/'
df_neural = pd.read_csv(os.path.join(subj_list_dir, 'neural_subj_list_N53.csv'))
subj_list_neural = df_neural['subjID']
print(f'neural: N = {len(subj_list_neural)}')
subj_list = subj_list_neural
nsubj = len(subj_list)



# Load Neural data - Pairwise ISC 
print()
print('================== Load data ==================')
data_dir = f'/data2/project_alcohol_dtx/movie_watching_output/{ROI}/'
file_dir = os.path.join(data_dir, '7_0_dynamic_ISC_regression/')
file_list = [i for i in os.listdir(file_dir) if i.startswith(input_prefix)]
print(f'roi_list: N = {len(file_list)}')
print()

all_rois_rlt = {}
for file in file_list:
    roi = file.split('motions_')[1].replace('.pickle', '')
    data_path = os.path.join(file_dir, file)
    # load the dictionary (pickle file )
    with open(data_path, 'rb') as f:
        rlt_dict = pickle.load(f)
    print(roi)
    all_rois_rlt[roi] = rlt_dict
print('===============================================')
                         
print()

exp_pair = '0_1'
var_list = list(rlt_dict[exp_pair].index)
print('variable list:', var_list)
print()
pairs = list(rlt_dict.keys())


# Read behavioral data 
behav_dir = './0_behav_data_preprocess/processed_data/'
behav_path = os.path.join(behav_dir, 'df_all_pca_N53_filtered_sleep_motion.csv')
df_all = pd.read_csv(behav_path)
df_AUD = df_all.drop_duplicates(subset=['subjID'])
df_AUD = df_AUD[['subjID', 'PC1_AUD', 'DSM.5_score']].reset_index(drop = True)
print(f'N of subject from behavioral data: {len(df_AUD)}')

# Speech data
import pickle
voice_path = '/data2/project_alcohol_dtx/voice_data/voice_data_processed/voice_data_word_embeddings_n61_BPE_Tokens_ST_SentenceTransformer_Q2.pickle'
with open(voice_path, 'rb') as handle:
    embedding_dict = pickle.load(handle)

# Motion data
# motion_file = './1_fMRI_data_preprocess/output/meanFD_n53.csv'
# df_motion = pd.read_csv(motion_file)
# BEHAV = 'meanFD_after_censoring'
# behavior_MOTION = df_motion[BEHAV]
# behavior_MOTION = np.array(behavior_MOTION)
# behav_rank_motion = rankdata(behavior_MOTION)



##########################################################
## 2. Similarity matrix
##########################################################
### 2.1. Pairwise matrix of beta coefficients
def extract_upper_tri(arr): # Function to Extract only the upper triangle 
    # arr = beta_matrix_dict['drinking_alcohol']
    upper_triangle = arr.copy()
    upper_triangle[np.tril_indices_from(upper_triangle)] = np.nan

    return(upper_triangle)

roi_list = list(all_rois_rlt.keys())
# Create beta coefficient matrix 
all_beta_matrix_dict = {}
for roi in roi_list:
    beta_matrix_dict = {} 

    rlt_dict = all_rois_rlt[roi]
    for var in var_list:     
        var_values = [rlt_dict[pair].loc[var, 'coefficient'] for pair in pairs]
        
        beta_matrix_pair = np.full((nsubj, nsubj), np.nan)
        for p, pair in enumerate(pairs): 
        
            s1 = int(pair.split('_')[0])
            s2 = int(pair.split('_')[1])
        
            beta_matrix_pair[s1, s2] = var_values[p]
        beta_matrix_dict[var] = beta_matrix_pair
    all_beta_matrix_dict[roi] = beta_matrix_dict

### 2.2. Behavioral similarity matrix
from function_compute_similarity import compute_similarity_matrix_NN, compute_similarity_matrix_ANNAK, compute_similarity_matrix_CORR, compute_cosine_similarity, compute_similarity_matrix_DISTANCE, compute_jaccard_similarity
def read_beav_similarity_matrix(behav_mat_dir, filename):
    file_path = os.path.join(behav_mat_dir, filename)
    with open(file_path, 'rb') as f:
        similarity_matrix = pickle.load(f)

    return(similarity_matrix)

# Load Behavioral similarity matrix
behav_mat_dir = '/data2/project_alcohol_dtx/movie_watching_output/behav_similarity_matrix/'

# behav_similarity_AUD_PCA_NN = read_beav_similarity_matrix(behav_mat_dir, 'PC1_AUD_NN_similarity_matrix_N53.pkl')
# behav_similarity_AUD_PCA_ANNAK = read_beav_similarity_matrix(behav_mat_dir, 'PC1_AUD_ANNAK_similarity_matrix_N53.pkl')

# behav_similarity_AUD_DSM_NN = read_beav_similarity_matrix(behav_mat_dir, 'DSM.5_score_NN_similarity_matrix_N53.pkl')
# behav_similarity_AUD_DSM_ANNAK = read_beav_similarity_matrix(behav_mat_dir, 'DSM.5_score_ANNAK_similarity_matrix_N53.pkl')
# behav_similarity_AUD_DSM_jaccard = read_beav_similarity_matrix(behav_mat_dir, 'DSM.5_score_jaccard_similarity_matrix_N53.pkl')

# behav_similarity_speech_cosine = read_beav_similarity_matrix(behav_mat_dir, 'speech_similarity_matrix_N53.pkl')
behav_similarity_speech_BPE_ST_cosine = read_beav_similarity_matrix(behav_mat_dir, 'speech_BPE_ST_Sentence_Transformer_similarity_matrix_N53.pkl')
# behav_similarity_speech_label_jaccard = read_beav_similarity_matrix(behav_mat_dir, 'speech_label_jaccard_similarity_matrix_N53.pkl')

# behav_similarity_CRAVING_corr = read_beav_similarity_matrix(behav_mat_dir, 'craving_corr_similarity_matrix_N53.pkl')
# behav_similarity_CRAVING_dist = read_beav_similarity_matrix(behav_mat_dir, 'craving_dist_similarity_matrix_N53.pkl')

# behav_similarity_SELF_corr = read_beav_similarity_matrix(behav_mat_dir, 'self_ref_corr_similarity_matrix_N53.pkl')
# behav_similarity_SELF_dist = read_beav_similarity_matrix(behav_mat_dir, 'self_ref_dist_similarity_matrix_N53.pkl')

# behav_similarity_MOTION_ANNAK = compute_similarity_matrix_ANNAK(subj_list=subj_list, behav_rank = behav_rank_motion)



# extract valid values from the similarity matrices 
# behav_similarity_AUD_PCA_NN_triu = extract_upper_tri(arr = behav_similarity_AUD_PCA_NN)
# behav_similarity_AUD_PCA_ANNAK_triu = extract_upper_tri(arr = behav_similarity_AUD_PCA_ANNAK)

# behav_similarity_AUD_DSM_NN_triu = extract_upper_tri(arr = behav_similarity_AUD_DSM_NN)
# behav_similarity_AUD_DSM_ANNAK_triu = extract_upper_tri(arr = behav_similarity_AUD_DSM_ANNAK)
# behav_similarity_AUD_DSM_jaccard_triu = extract_upper_tri(arr = behav_similarity_AUD_DSM_jaccard)

# behav_similarity_SELF_corr_triu = extract_upper_tri(arr = behav_similarity_SELF_corr)
# behav_similarity_SELF_dist_triu = extract_upper_tri(arr = behav_similarity_SELF_dist)

# behav_similarity_CRAVING_corr_triu = extract_upper_tri(arr = behav_similarity_CRAVING_corr)
# behav_similarity_CRAVING_dist_triu = extract_upper_tri(arr = behav_similarity_CRAVING_dist)

# behav_similarity_speech_cosine_triu = extract_upper_tri(arr = behav_similarity_speech_cosine)
behav_similarity_speech_BPE_ST_cosine_triu = extract_upper_tri(arr = behav_similarity_speech_BPE_ST_cosine)

# behav_similarity_speech_label_jaccard_triu = extract_upper_tri(arr = behav_similarity_speech_label_jaccard)

# behav_similarity_MOTION_ANNAK_triu = extract_upper_tri(arr = behav_similarity_MOTION_ANNAK)


##########################################################
## 3. Functions to check correlation
##########################################################
from joblib import Parallel, delayed
from tqdm import tqdm
import random
from sklearn.utils import check_random_state
random_state = 2024
random_state = check_random_state(random_state)


def correlation_permutation_test(sim_i, sim_j, label_i, label_j, SH_behav, similarity_function, subj_list, N_PERMUTE): 
    # Prepare dataframe, MAKE this as dataframe, to be shuffled

    # get correlation
    flat_i = flatten_rmna(sim_i)
    flat_j = flatten_rmna(sim_j)
    # print(len(flat_i), len(flat_j))
    r_corr, _ = spearmanr(flat_i, flat_j)

    # run permutation testing
    node_permuted_r_corr = []

    def permute_and_run_correlation(seed):
        if similarity_function == compute_cosine_similarity:
            n_subj = len(subj_list)
            SH_cols = list(SH_behav.columns)
            random.shuffle(SH_cols)
            SH_behav.columns = SH_cols # re-assign the shuffled subject name 
        
            # SH_behav_similarity_corr = similarity_function(subj_list, SH_behav_df)
            # sim_j_SH = extract_upper_tri(arr = SH_behav_similarity_corr)
            SH_embedding_sim = np.zeros((n_subj, n_subj))
            
            for s1, sub1 in enumerate(subj_list):
                for s2, sub2 in enumerate(subj_list[s1 + 1:], start = s1 + 1): # Start from si to avoid redundant pairs        
                    sim = similarity_function(SH_behav[sub1], SH_behav[sub2])
                    SH_embedding_sim[s1, s2] = sim
            sim_j_SH = SH_embedding_sim
            
        elif similarity_function == compute_similarity_matrix_CORR: 
            if 'CRAVING' in label_j:
                BEHAV = 'craving'
            elif 'SELF' in label_j:
                BEHAV = 'self_ref'
            # SH_behav should be dictionary
            df_SH_dict = SH_behav.copy()
            
            # Shuffle the subject IDs
            unique_ids = list(df_SH_dict.keys())
            shuffled_ids = np.random.permutation(unique_ids)
            # Create a mapping dictionary from original IDs to shuffled IDs
            id_mapping = dict(zip(unique_ids, shuffled_ids))
            
            # Map the shuffled IDs back to the dictionary
            df_SH_shuffled_dict = {id_mapping[subjID]: df_SH_dict[subjID] for subjID in df_SH_dict}
            sim_j_SH = compute_similarity_matrix_CORR(subj_list, BEHAV, df_SH_shuffled_dict)
            
        elif similarity_function == compute_similarity_matrix_DISTANCE: 
            # SH_behav should be dictionary
            if 'CRAVING' in label_j:
                BEHAV = 'craving'
                N_BEHAV_RSP = 20
            elif 'SELF' in label_j:
                BEHAV = 'self_ref'
                N_BEHAV_RSP = 10
                
            df_SH_dict = SH_behav.copy()
            
            # Shuffle the subject IDs
            unique_ids = list(df_SH_dict.keys())
            shuffled_ids = np.random.permutation(unique_ids)
            
            # Create a mapping dictionary from original IDs to shuffled IDs
            id_mapping = dict(zip(unique_ids, shuffled_ids))
            
            # Map the shuffled IDs back to the dictionary
            df_SH_shuffled_dict = {id_mapping[subjID]: df_SH_dict[subjID] for subjID in df_SH_dict}
            sim_j_SH = compute_similarity_matrix_DISTANCE(subj_list, BEHAV, N_BEHAV_RSP, df_SH_shuffled_dict)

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
            sim_j_SH = compute_jaccard_similarity(subj_list, df_SH_shuffled_dict)
            
        else: 
            random.shuffle(SH_behav)
            sim_j_SH = similarity_function(subj_list, SH_behav)
            
        # Compute Spearman correlation coefficient
        sim_j_SH = extract_upper_tri(arr = sim_j_SH)
        flat_j_SH = flatten_rmna(sim_j_SH)
        coef_corr_SH, _ = spearmanr(flat_i, flat_j_SH)
        
        return coef_corr_SH

    permuted_coefs = Parallel(n_jobs = -1)(delayed(permute_and_run_correlation)(seed) for seed in tqdm(range(N_PERMUTE), desc = f'{label_i} & {label_j}'))
    
    p_corr = _calc_pvalue(permuted_coefs, r_corr, tail = 2)

        
    # print(f'r = {r_corr:.3f} (p = {p_corr:.5f}) {sig}')
    
    return(r_corr, p_corr, permuted_coefs) 
    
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
    
def draw_histogram(COEF, PERMUTED_COEFS, label_i, label_j):
    plt.hist(PERMUTED_COEFS, bins = 20, color = 'grey') # plot permuted beta coef as histogram
    plt.vlines(x = COEF, ymin = 0, ymax = 800, color = 'blue') # plot actual beta coef as vertical line 
    plt.title(f'{label_i} & {label_j}', fontsize = 20)
    plt.ylabel('frequency', fontsize = 15)
    plt.xlabel('permutated r', fontsize = 15)
    if COEF > 0: 
        plt.annotate('r' + f'={COEF:.3f}', xy=(COEF, 700), xytext=(COEF*1.05, 700), fontsize= 20, color = 'blue')
    else: 
        plt.annotate('r' + f'={COEF:.3f}', xy=(COEF, 700), xytext=(COEF*0.95, 700), fontsize= 20, color = 'blue')
    
    plt.gca().spines['top'].set_visible(False)  # Remove top spine
    plt.gca().spines['right'].set_visible(False)  # Remove right spine

    plt.show()

def flatten_rmna(MAT):
    flat_MAT = MAT.flatten() 
    non_nan_mask = ~np.isnan(flat_MAT)
    flat_MAT_non_nan = flat_MAT[non_nan_mask]
    return(flat_MAT_non_nan)


##########################################################
## 4. Behavioral data for permutation
##########################################################
# speech data
embeddings_matrix = np.stack([embedding for embedding in embedding_dict.values()])
embeddings_matrix_transposed = embeddings_matrix.T
df_embeddings = pd.DataFrame(embeddings_matrix_transposed, columns=embedding_dict.keys())
df_embeddings.head()
df_embeddings = df_embeddings[subj_list]
behav_speech = df_embeddings.copy()

# # speech data - Okt_KoBERT
# embeddings_matrix = np.stack([embedding for embedding in embedding_dict_Okt_KoBERT.values()])
# embeddings_matrix_transposed = embeddings_matrix.T
# df_embeddings = pd.DataFrame(embeddings_matrix_transposed, columns=embedding_dict_Okt_KoBERT.keys())
# df_embeddings.head()
# df_embeddings = df_embeddings[subj_list]
# df_embeddings_Okt_KoBERT = df_embeddings

# # AUD 
# behav_rank_AUD_PCA = rankdata(df_AUD['PC1_AUD'])
# behav_rank_AUD_DSM = rankdata(df_AUD['DSM.5_score'])
# behav_speech_MUL = df_embeddings_MUL.copy() 
# behav_speech_Okt_KoBERT = df_embeddings_Okt_KoBERT.copy() 

# # craving
# BEHAV = 'craving'
# behav_df = df_all[['subjID', 'movie', BEHAV]]
# behav_dict = dict()
# unique_subjIDs = list(np.unique(behav_df['subjID']))
# for subjID in unique_subjIDs:
#     behav_dict[subjID] = behav_df[behav_df['subjID'] == subjID][['movie', BEHAV]].set_index('movie') # SHOULD NOT 
# behav_dict_craving = behav_dict

# BEHAV = 'self_ref'
# behav_df = df_all[['subjID', 'movie', BEHAV]]
# behav_dict = dict()
# unique_subjIDs = list(np.unique(behav_df['subjID']))
# for subjID in unique_subjIDs:
#     behav_dict[subjID] = behav_df[behav_df['subjID'] == subjID][['movie', BEHAV]].set_index('movie') # SHOULD NOT 
# behav_dict_self = behav_dict

# # dsm_pattern
# cols = [col for col in df_all.columns if col.startswith('DSM_')]
# cols.append('subjID')
# df_dsm = df_all[cols].drop_duplicates(subset=['subjID']).reset_index(drop = True)
# df_dsm_dict = dict()

# unique_subjIDs = list(np.unique(df_dsm['subjID']))
# cols = [col for col in df_all.columns if col.startswith('DSM_')]
# for subjID in unique_subjIDs:
#     df_dsm_dict[subjID] = list(df_dsm[df_dsm['subjID'] == subjID][cols].values[0])
# behav_dsm_pattern_dict = df_dsm_dict

# # speech pattern
# label_path = '/data2/project_alcohol_dtx/voice_data/voice_data_processed/voice_data_Q2_N64_labeled_cleaned_v3.csv'
# df_speech_label = pd.read_csv(label_path).drop(columns = ['Doc'])
# BEHAV = 'speech_label'
# df_speech_label_dict = dict()
# unique_subjIDs = list(np.unique(df_speech_label['subjID']))
# cols = [col for col in df_speech_label.columns if col.startswith('drink_')]
# for subjID in unique_subjIDs:
#     df_speech_label_dict[subjID] = list(df_speech_label[df_speech_label['subjID'] == subjID][cols].values[0])
# # behav_rank_motion: defined above 


##########################################################
## 5. Run correlation
##########################################################
# List of variables 
behav_sim_list = [behav_similarity_speech_BPE_ST_cosine_triu]
behav_labels = ['SPEECH_BPE_ST']
behav_list = [behav_speech]
similarity_functions = [compute_cosine_similarity]
# behav_sim_list = [behav_similarity_AUD_PCA_NN_triu, behav_similarity_AUD_PCA_ANNAK_triu, 
#                   behav_similarity_AUD_DSM_NN_triu, behav_similarity_AUD_DSM_ANNAK_triu, behav_similarity_AUD_DSM_jaccard_triu,
#                   behav_similarity_SELF_corr_triu, behav_similarity_SELF_dist_triu, 
#                   behav_similarity_CRAVING_corr_triu, behav_similarity_CRAVING_dist_triu, 
#                   behav_similarity_speech_cosine_triu, behav_similarity_speech_Okt_KoBERT_cosine_triu, behav_similarity_speech_label_jaccard_triu,
#                   behav_similarity_MOTION_ANNAK_triu]

# behav_labels = ['AUD_PCA_nn', 'AUD_PCA_annak', 
#                 'AUD_DSM_nn', 'AUD_DSM_annak', 'AUD_DSM_jaccard',
#                 'SELF_corr', 'SELF_dist',
#                 'CRAVING_corr', 'CRAVING_dist',
#                 'SPEECH_cosine', 'SPEECH_Okt_KoBERT','SPEECH_LABEL_jaccard',
#                 'MOTION_annak']

# behav_list = [behav_rank_AUD_PCA, behav_rank_AUD_PCA, 
#               behav_rank_AUD_DSM, behav_rank_AUD_DSM, behav_dsm_pattern_dict, 
#               behav_dict_self, behav_dict_self, 
#               behav_dict_craving, behav_dict_craving,
#               behav_speech_MUL, behav_speech_Okt_KoBERT, df_speech_label_dict, 
#               behav_rank_motion]

# similarity_functions = [compute_similarity_matrix_NN, compute_similarity_matrix_ANNAK,
#                         compute_similarity_matrix_NN, compute_similarity_matrix_ANNAK, compute_jaccard_similarity,
#                         compute_similarity_matrix_CORR, compute_similarity_matrix_DISTANCE,
#                         compute_similarity_matrix_CORR, compute_similarity_matrix_DISTANCE,
#                         compute_cosine_similarity, compute_cosine_similarity, compute_jaccard_similarity,
#                         compute_similarity_matrix_ANNAK]

save_dir = os.path.join(data_dir, '7_1_dynamic_ISC_regression_results_BPE_ST')
if not os.path.isdir(save_dir):
    os.mkdir(save_dir)

for ri, roi in enumerate(roi_list): 
    print()
    print('====================', f'[{ri+1}/{len(roi_list)}] {roi}', '====================')
    beta_alcohol_motion = extract_upper_tri(all_beta_matrix_dict[roi]['alcohol_motion'])
    beta_food_motion = extract_upper_tri(all_beta_matrix_dict[roi]['food_motion'])
    
    beta_list = [beta_alcohol_motion, beta_food_motion]
    beta_label = ['beta_alcohol_motion', 'beta_food_motion']

    # get results
    df_rlt = pd.DataFrame() 
    
    c = 0
    for i in range(len(beta_list)): 
        sim_i = beta_list[i]
        label_i = beta_label[i]
    
        for j in range(len(behav_sim_list)): 
            sim_j = behav_sim_list[j]
            label_j = behav_labels[j]
            behavior_SH = behav_list[j]
            similarity_function = similarity_functions[j]
    
            coef, nonparametric_p, permuted_coefs = correlation_permutation_test(sim_i, sim_j, label_i, label_j, behavior_SH, similarity_function, subj_list, N_PERMUTE)
    
    
            df_rlt.loc[c, 'var1'] = label_i
            df_rlt.loc[c, 'var2'] = label_j
            df_rlt.loc[c, 'corr'] = coef
            df_rlt.loc[c, 'nonparametric_p'] = nonparametric_p
            c = c + 1

    # save results
    save_name = f'{output_prefix}_dynamicISC_reg_motions_correlation_results_{roi}_p{N_PERMUTE}.csv'
    save_path = os.path.join(save_dir, save_name)
    df_rlt.to_csv(save_path) 
    print(f'=> results saved in {save_path}')
    print(' ')

print('DONE!') 