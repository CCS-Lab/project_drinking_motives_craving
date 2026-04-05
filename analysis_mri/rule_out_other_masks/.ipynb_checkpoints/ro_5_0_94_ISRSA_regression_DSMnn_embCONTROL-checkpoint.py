import os
import glob
import pandas as pd
import numpy as np
import pickle
from function_compute_similarity import compute_similarity_matrix_CORR
from function_ISRSA_regression import regression_model, run_regression_model, regression_model_woIT, run_regression_model_woIT


####################################################################################
################################## THINGS TO CHANGE ################################
####################################################################################
tmp_label = '5_0_94' # :CHANGE

# Load Behavioral similarity matrix
behav_mat_dir = '/data2/project_alcohol_dtx/movie_watching_output/behav_similarity_matrix/'

X1_BEHAV = 'DSM.5_score' # :CHANGE
X1_SIM_TYPE = 'NN' # :CHANGE
file_path = os.path.join(behav_mat_dir, 'DSM.5_score_NN_similarity_matrix_N53.pkl') # :CHANGE
with open(file_path, 'rb') as f:
    behav_similarity = pickle.load(f)
X1_behav_similarity = behav_similarity

X2_BEHAV = 'speech_control_BPE_ST_Sentence_Transformer' # :CHANGE
X2_SIM_TYPE = 'cosine' # :CHANGE
file_path = os.path.join(behav_mat_dir, 'speech_control_BPE_ST_Sentence_Transformer_similarity_matrix_N53.pkl') # :CHANGE
with open(file_path, 'rb') as f:
    behav_similarity = pickle.load(f)
X2_behav_similarity = behav_similarity




N_PERMUTE = 10000
####################################################################################
####################################################################################

behav_dir = '../0_behav_data_preprocess/processed_data/'
behav_path = os.path.join(behav_dir, 'df_all_pca_N53_filtered_sleep_motion.csv')
df_all = pd.read_csv(behav_path)

## Load data (for permuation test)
# Call Subj_list
subj_list_dir = '../subject_list/'
df_neural = pd.read_csv(os.path.join(subj_list_dir, 'neural_subj_list_N53.csv'))
subj_list_neural = df_neural['subjID']
print(f'neural: N = {len(subj_list_neural)}')
subj_list = subj_list_neural
n_subj = len(subj_list)

subj_mov_dict = {}
for subj in subj_list: 
    subj_mov_dict[subj] = list(df_all[df_all['subjID'] == subj]['movie'])
    # print(subj, len(subj_mov_dict[subj]))

TR = 2
LAG = 2 # Check the file name `ALL_shen_2mm_268_to_3mm_1_cleaned_interpolated_padding-5TR_lag-2TR_N37.csv
PADDING = 5 # This comes from `0_1_timelag_create_data_interpolate.ipynb` - How do you spare +-LAG of the timeseries 

def run_rule_out(ROI, prefix):
    label = f'{prefix}_{tmp_label}'

    print('')
    print('*********************************************')
    print(ROI, label)
    print('*********************************************')
    print('')

    data_dir = f'/data2/project_alcohol_dtx/movie_watching_output/{ROI}/'
    roi_list = [i for i in os.listdir(data_dir) if i.startswith(f'{ROI}_') and os.path.isdir(os.path.join(data_dir, i))]
    print('N of ROIs:', len(roi_list))
    
    file_path = os.path.join(data_dir, f'{ROI}_neural_similarity_matrix_N53.pkl')
    with open(file_path, 'rb') as f:
        neural_similarity_ROIS = pickle.load(f)
    
    
    roi_data_ALL = []
    roi_data_ALL_label = {}
    
    for r, roi in enumerate(roi_list): 
        neural_similarity = np.zeros((n_subj, n_subj))    
    
        roi_dir = os.path.join(data_dir, roi) 
        data_path = os.path.join(roi_dir, f'ALL_{roi}_interpolated_padding-{PADDING}TR_lag-{LAG}TR_N{n_subj}.csv')
        roi_data = pd.read_csv(data_path)    
                ##### Make the outlier movie time-series NaN (filter out sleep & motion movies using df_all)
        # Get list of all subjIDs and movies
        all_subj_ids = roi_data.columns[:-1]
        all_movies = roi_data['movie']
        
        # Create a mask for valid subjID and movie pairs
        mask = pd.DataFrame(index=roi_data.index, columns=roi_data.columns[:-1])
        for subj_id in all_subj_ids:
            for idx, movie in enumerate(all_movies):
                if subj_id in subj_mov_dict and movie in subj_mov_dict[subj_id]:
                    mask.at[idx, subj_id] = True
                else:
                    mask.at[idx, subj_id] = False
                    
        # Apply mask to roi_data
        roi_data_masked = roi_data.copy()
        for subj_id in all_subj_ids:
            roi_data_masked[subj_id] = roi_data[subj_id].where(mask[subj_id])
    
        
        roi_data_masked = roi_data_masked[[c for c in roi_data_masked.columns if c.startswith('sub-')]]
        tmp_roi_corr = pd.DataFrame() 
        roi_data_ALL.append(roi_data_masked)
        roi_data_ALL_label[r] = roi
    
    
    savedir = data_dir
    
    ex_node = 0
    Y = neural_similarity_ROIS[ex_node]
    Y_label = f'neural_node_{ex_node}'
    
    X1 = X1_behav_similarity
    X1_label = f'{X1_BEHAV}_{X1_SIM_TYPE}'
    
    X2 = X2_behav_similarity
    X2_label = f'{X2_BEHAV}_{X2_SIM_TYPE}'
    
    
    # with interaction term
    print('============================================================================')
    print(f'{Y_label} ~ {X1_label} + {X2_label} + {X1_label} * {X2_label}')
    print('============================================================================')
    regression_model(Y, X1, X2, Y_label, X1_label, X2_label)
    run_regression_model(X1, X2, Y, X1_label, X2_label, Y_label, 
                         ROI, N_PERMUTE, label, 
                         neural_similarity_ROIS, roi_data_ALL, roi_data_ALL_label, subj_list, savedir, roi_list)
    
    # without interaction term
    print('============================================================================')
    print(f'{Y_label} ~ {X1_label} + {X2_label}')
    print('============================================================================')
    regression_model_woIT(Y, X1, X2, Y_label, X1_label, X2_label)
    run_regression_model_woIT(X1, X2, Y, X1_label, X2_label, Y_label, 
                              ROI, N_PERMUTE, label, 
                              neural_similarity_ROIS, roi_data_ALL, roi_data_ALL_label, subj_list, savedir, roi_list)
    
    
####################################################################################
####################################################################################
# Load neural similarity matrix
# ROI = 'BRS_weightmap'
# prefix = 'ro_a'
# run_rule_out(ROI, prefix)

# ROI = 'PINE_weightmap'
# prefix = 'ro_b'
# run_rule_out(ROI, prefix)

ROI = 'NPS_weightmap'
prefix = 'ro_c'
run_rule_out(ROI, prefix)
####################################################################################
####################################################################################