# # IS-RSA (whole-brain, Outliers removed; OLrm) speech_cosine
# _Mina Kwon_
import os
import glob
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
import json
from sklearn.metrics import pairwise_distances
from nltools.data import Brain_Data, Adjacency
import pickle
from scipy.stats import rankdata
from function_compute_similarity import compute_similarity_matrix_NN, compute_similarity_matrix_ANNAK, compute_similarity_matrix_CORR, compute_cosine_similarity, compute_similarity_matrix_DISTANCE, compute_jaccard_similarity
from function_ISRSA import ISRSA_permutation_test


behav_dir = './0_behav_data_preprocess/processed_data/'
behav_path = os.path.join(behav_dir, 'df_all_pca_N53_filtered_sleep_motion.csv')
df_all = pd.read_csv(behav_path)

## Load data (for permuation test)
# Call Subj_list
subj_list_dir = './subject_list/'
df_neural = pd.read_csv(os.path.join(subj_list_dir, 'neural_subj_list_N53.csv'))
subj_list_neural = df_neural['subjID']
print(f'neural: N = {len(subj_list_neural)}')
subj_list = subj_list_neural
n_subj = len(subj_list)


####################################################################################
################################## THINGS TO CHANGE ################################
####################################################################################
# Load Behavioral similarity matrix
behav_mat_dir = '/data2/project_alcohol_dtx/movie_watching_output/behav_similarity_matrix/'
file_path = os.path.join(behav_mat_dir, 'speech_label_jaccard_similarity_matrix_N53.pkl') # :CHANGE
with open(file_path, 'rb') as f:
    behav_similarity = pickle.load(f)

BEHAV = 'speech_label' # :CHANGE
SIM_TYPE = 'jaccard' # :CHANGE
label = 'c_42_1_90' # :CHANGE
similarity_function = compute_jaccard_similarity # :CHANGE

NUM_CORE = 4
N_PERMUTE = 10000


# Read speech label data
label_path = '/data2/project_alcohol_dtx/voice_data/voice_data_processed/voice_data_Q2_N64_labeled_cleaned_v3.csv'
df_speech_label = pd.read_csv(label_path).drop(columns = ['Doc'])

# Behavioral data for permutation test:CHANGE
df_speech_label_dict = dict()
unique_subjIDs = list(np.unique(df_speech_label['subjID']))
cols = [col for col in df_speech_label.columns if col.startswith('drink_')]
for subjID in unique_subjIDs:
    df_speech_label_dict[subjID] = list(df_speech_label[df_speech_label['subjID'] == subjID][cols].values[0])

SH_behav = df_speech_label_dict

####################################################################################
####################################################################################


## Compute correlation between neural & behavioral similarity matrix
from multiprocessing import Pool, Manager
from tqdm import tqdm
from sklearn.utils import check_random_state
random_state = 2024
random_state = check_random_state(random_state)
random_state


# Load neural similarity matrix
ROI = 'shen_2mm_268_to_3mm'
data_dir = f'/data2/project_alcohol_dtx/movie_watching_output/{ROI}/'
roi_list = [i for i in os.listdir(data_dir) if i.startswith(f'{ROI}_') and os.path.isdir(os.path.join(data_dir, i))]
print('N of ROIs:', len(roi_list))

var_list = ['alcohol', 'food']
for VAR_TYPE in var_list:
    print()
    print('==========================================')
    print(VAR_TYPE)
    print('==========================================')
    print()
    
    file_path = os.path.join(data_dir, f'{ROI}_neural_similarity_matrix_{VAR_TYPE}_N53_matched.pkl')
    with open(file_path, 'rb') as f:
        neural_similarity_ROIS = pickle.load(f)

    # RUN!
    manager = Manager()
    shared_r_corr = manager.dict()
    shared_permuted_r_corr = manager.dict()
    shared_p_corr = manager.dict()
    
    shared_data = {
        'r_corr': shared_r_corr,
        'permuted_r_corr': shared_permuted_r_corr,
        'p_corr': shared_p_corr
    }
    
    single_node_info = [(shared_data, node, subj_list, neural_similarity_ROIS[node], behav_similarity, N_PERMUTE, SH_behav, BEHAV, similarity_function) for node in range(len(roi_list))]
    
    # Run parallel function 
    with Pool(processes=NUM_CORE) as pool:
        for _ in tqdm(pool.starmap(ISRSA_permutation_test, single_node_info), total=len(single_node_info)):
            pass
    
    # Extract values
    r_corr_SHbehav = dict(sorted(shared_data['r_corr'].items()))
    permuted_r_corr_SHbehav = dict(sorted(shared_data['permuted_r_corr'].items()))
    p_corr_SHbehav = dict(sorted(shared_data['p_corr'].items()))
    
    # save results
    df_rlt = pd.DataFrame()
    for r, roi in enumerate(roi_list): 
        df_rlt.loc[r, 'ROI'] = roi
        df_rlt.loc[r, 'r_corr'] = r_corr_SHbehav[r]
        df_rlt.loc[r, 'p_corr'] = p_corr_SHbehav[r]
    
    # Save the dictionary to a file
    savedir = data_dir
    savename = f'{label}_{ROI}_ISRSA-{BEHAV}_{SIM_TYPE}_N{len(subj_list)}_{VAR_TYPE}_OLrm_matched.csv'
    savepath = os.path.join(savedir, savename)
    df_rlt.to_csv(savepath, index= 0)
    print(savepath)
    
    # Save permuted values as json file 
    savename = f'{label}_{ROI}_ISRSA-{BEHAV}_{SIM_TYPE}-permutedrCORR_N{len(subj_list)}_{VAR_TYPE}_OLrm_matched.json'
    savepath = os.path.join(savedir, savename)
    with open(savepath, 'w') as f:
        json.dump(permuted_r_corr_SHbehav, f)
    

print('#############################################')
print('done')
print('#############################################')

