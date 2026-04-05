# Codes to compute similarity matrix 

### example
# behav_similarity_AUD_NN = compute_similarity_matrix_NN(subj_list, behav_rank_AUD)
# behav_similarity_AUD_ANNAK = compute_similarity_matrix_ANNAK(subj_list, behav_rank_AUD)
# behav_similarity_SELF_corr = compute_similarity_matrix_CORR(subj_list, behavior_self)

### caution! 
# for compute_similarity_matrix_NN & compute_similarity_matrix_ANNAK, behav_rank should be rank!
# ex) behav_rank_AUD = rankdata(behavior_AUD)!!!!


import numpy as np
import pandas as pd
import statsmodels.api as sm
from scipy.stats import pearsonr, spearmanr


def compute_similarity_matrix_NN(subj_list, behav_rank):
    if len(subj_list) != len(behav_rank):
        raise ValueError("The length of subj_list must match the length of behav_rank. CHECK INPUT DATA!")
        
    n_subj = len(subj_list)
    behav_similarity_ec = np.zeros((n_subj, n_subj))

    for s1, subj1 in enumerate(subj_list):
        for s2, subj2 in enumerate(subj_list[s1+1:], start=s1+1):
            behav_1 = behav_rank[s1]
            behav_2 = behav_rank[s2]
    
            # Euclidian distance
            behav_similarity_ec[s1, s2] = np.abs(behav_1 - behav_2)  # Normalized absolute difference from 1 (0: highly similar, 1: highly dissimilar)
            
            if behav_similarity_ec[s1, s2] == 0: # having the same rank!!!!!!
                # print('[NN model]')
                # print(subj1, f': {behav_1}')
                # print(subj2, f': {behav_2}')
                # print()
                behav_similarity_ec[s1, s2]  = 999
                
    ### Process NN
    non_zero_mask = behav_similarity_ec != 0
    behav_similarity_ec_nonzero = behav_similarity_ec[non_zero_mask]
    behav_similarity_ec_nonzero[behav_similarity_ec_nonzero == 999] = 0
    behav_similarity_ec_sim = np.exp(-1 * behav_similarity_ec/ behav_similarity_ec_nonzero.std()) # Calculate std after removing zero! can do it after removing it.. but wanted to keep the matrix format!! 
    behav_similarity_ec_sim[behav_similarity_ec_sim == 1] = 0

    return(behav_similarity_ec_sim)


def compute_similarity_matrix_ANNAK(subj_list, behav_rank):
    if len(subj_list) != len(behav_rank):
        raise ValueError("The length of subj_list must match the length of behav_rank. CHECK INPUT DATA!")
        
    n_subj = len(subj_list)
    behav_similarity_ANNAK = np.zeros((n_subj, n_subj))

    for s1, subj1 in enumerate(subj_list):
        for s2, subj2 in enumerate(subj_list[s1+1:], start=s1+1):
            behav_1 = behav_rank[s1]
            behav_2 = behav_rank[s2]
                
            # Anna-K
            behav_similarity_ANNAK[s1, s2] = np.mean([behav_1, behav_2])/n_subj
        
    return(behav_similarity_ANNAK)


def compute_similarity_matrix_CORR_old(subj_list, BEHAV, df_all):
    if len(subj_list) != len(np.unique(df_all['subjID'])):
        raise ValueError("The length of subj_list must match the length of df_all[subjID]. CHECK INPUT DATA!")
    n_subj = len(subj_list)
    behav_similarity_corr = np.zeros((n_subj, n_subj))

    for s1, subj1 in enumerate(subj_list):
        df_subj_1 = df_all[df_all['subjID'] == subj1][[BEHAV, 'movie']].reset_index(drop=True)
        for s2 in range(s1 + 1, n_subj):
            subj2 = subj_list[s2]
            df_subj_2 = df_all[df_all['subjID'] == subj2][[BEHAV, 'movie']].reset_index(drop=True)

            # concat
            df_concat = pd.merge(df_subj_1, df_subj_2, on = 'movie', how = 'inner').reset_index(drop = True)
    
            behav_1 = df_concat[f'{BEHAV}_x']
            behav_2 = df_concat[f'{BEHAV}_y']
            
            # Compute correlation 
            if np.std(behav_1) * np.std(behav_2) != 0:
                corr, _ = pearsonr(behav_1, behav_2)
            else:
                corr = np.nan

            behav_similarity_corr[s1, s2] = corr
                
    return(behav_similarity_corr) 

def compute_similarity_matrix_CORR(subj_list, BEHAV, DATA):
    if len(subj_list) != len(DATA):
        raise ValueError("The length of subj_list must match the length of DATA[subjID]. CHECK INPUT DATA!")
    
    n_subj = len(subj_list)
    behav_similarity_corr = np.zeros((n_subj, n_subj))
    
    for s1, subj1 in enumerate(subj_list):
        behav_1 = DATA[subj1][BEHAV]
        for s2 in range(s1 + 1, n_subj):
            subj2 = subj_list[s2]
            behav_2 = DATA[subj2][BEHAV]
    
            # Find common movies
            common_movies = behav_1.index.intersection(behav_2.index)
    
            if not common_movies.empty:
                behav_1_common = behav_1.loc[common_movies]
                behav_2_common = behav_2.loc[common_movies]
    
                if np.std(behav_1_common) * np.std(behav_2_common) != 0:
                    corr, _ = pearsonr(behav_1_common, behav_2_common)
                else:
                    corr = np.nan
    
                behav_similarity_corr[s1, s2] = corr

    return behav_similarity_corr

def compute_similarity_matrix_DISTANCE(subj_list, BEHAV, N_BEHAV_RSP, DATA):
    # N_BEHAV_RSP:int - maximum number of responses, to divide abs_diff into, and make [abs_diff_perc]
    # DATA should be dictionary!
    if len(subj_list) != len(DATA):
        raise ValueError("The length of subj_list must match the length of DATA[subjID]. CHECK INPUT DATA!")
    
    n_subj = len(subj_list)
    behav_similarity_dist = np.zeros((n_subj, n_subj))
    
    for s1, subj1 in enumerate(subj_list):
        behav_1 = DATA[subj1][BEHAV]
        for s2 in range(s1 + 1, n_subj):
            subj2 = subj_list[s2]
            behav_2 = DATA[subj2][BEHAV]
    
            # Find common movies
            common_movies = behav_1.index.intersection(behav_2.index)
    
            if not common_movies.empty:
                behav_1_common = behav_1.loc[common_movies]
                behav_2_common = behav_2.loc[common_movies]
                
                # Compute distance
                abs_diff = abs(behav_1_common - behav_2_common)
                abs_diff_perc = abs_diff / N_BEHAV_RSP
                similarity_score = 1 - abs_diff_perc.mean()

                behav_similarity_dist[s1, s2] = similarity_score

    return behav_similarity_dist


def compute_cosine_similarity(embedding_1, embedding_2):
    # Compute the dot product between the two embeddings
    dot_product = np.dot(embedding_1, embedding_2)
    
    # Compute the magnitudes (norms) of each embedding
    magnitude_i = np.linalg.norm(embedding_1)
    magnitude_j = np.linalg.norm(embedding_2)
    
    # Compute the cosine similarity
    cosine_similarity = dot_product / (magnitude_i * magnitude_j)
    
    return cosine_similarity

def compute_jaccard_similarity(subj_list, DATA):
    n_subj = len(subj_list)
    behav_similarity_jac = np.zeros((n_subj, n_subj))
    
    for s1, subj1 in enumerate(subj_list):
        behav_1 = DATA[subj1]
        for s2 in range(s1 + 1, len(subj_list)):
            subj2 = subj_list[s2]
            behav_2 = DATA[subj2]
    
            # Calculate the intersection and union
            intersection = np.sum(np.logical_and(behav_1, behav_2))
            union = np.sum(np.logical_or(behav_1, behav_2))
    
            if union != 0:
                sim = intersection / union
            if union == 0: # meaning that both has all 0 
                sim = 1
            behav_similarity_jac[s1, s2] = sim
            
    return(behav_similarity_jac)
    
# import tensorflow as tf
# def compute_cosine_similarity(embedding_1, embedding_2): 
#     # compute cosine similarities
#     dot_product = tf.reduce_sum(tf.multiply(embedding_1, embedding_2), axis=-1)
    
#     # Compute magnitudes
#     magnitude_i = tf.norm(embedding_1, axis=-1)
#     magnitude_j = tf.norm(embedding_2, axis=-1)
    
#     # Compute cosine similarity
#     cosine_similarity = dot_product / (magnitude_i * magnitude_j)
#     # Get the cosine similarity value as a NumPy array
#     cosine_similarity_value = cosine_similarity.numpy()

        
#     return(cosine_similarity_value)