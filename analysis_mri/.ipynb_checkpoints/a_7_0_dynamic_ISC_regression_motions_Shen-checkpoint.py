# ## Regression based on Dynamic temporal ISC (whole-brain, Outliers removed; OLrm) 
# ### Only using [drinking alcohol & eating food] 

# ref: https://github.com/hyssong/NarrativeEngagement/blob/main/code/analysis/dynISC.m (By Hayoung Song) 

# - Check 'movie_order' to make it work for all data 
# - reversed: (ALC036 ~ , 2024.02.07 collected~)

# _Mina Kwon_


import os
import glob
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import pearsonr, spearmanr
from natsort import natsorted
import pickle
import seaborn as sns

################## CHANGE ##################
ROI = 'shen_2mm_268_to_3mm'
input_prefix = 'a_6_0'
output_prefix = 'a_7_0'
LAG = 2
wsize = 10
num_cores = 12  # Number of cores to use
#############################################


# Call Subj_list
subj_list_dir = './subject_list/'
df_neural = pd.read_csv(os.path.join(subj_list_dir, 'neural_subj_list_N53.csv'))
subj_list_neural = df_neural['subjID']
print(f'neural: N = {len(subj_list_neural)}')
subj_list = subj_list_neural
nsubj = len(subj_list)


### load data
data_dir = f'/data2/project_alcohol_dtx/movie_watching_output/{ROI}/'

# Load subject ID 
filename = f'{input_prefix}_{ROI}_dynamicISC_lag-{LAG}TR_N{nsubj}_WS{wsize}_OLrm.pkl'
data_path = os.path.join(data_dir, filename)
# load the dictionary (pickle file)
with open(data_path, 'rb') as f:
    tcwin_dict = pickle.load(f)
    
roi_list = list(tcwin_dict.keys())

# Load subject ID 
filename = f'{input_prefix}_{ROI}_dynamicISC_lag-{LAG}TR_N{nsubj}_WS{wsize}_OLrm_subjlist.txt'
data_path = os.path.join(data_dir, filename)

# load the dictionary (pickle file)
with open(data_path, 'r') as file:
    content = file.read() 
    neural_subj_list = content.split('\n')
print(f'subj_list: N = {len(neural_subj_list)}') # outliers already excluded in the dataframe

file_dir = os.path.join(data_dir, '6_1_dynamic_ISC')
roi_list = [i for i in os.listdir(file_dir) if i.endswith('pkl')]
print(f'roi_list: N = {len(roi_list)}') # outliers already excluded in the dataframe

behav_dir = './0_behav_data_preprocess/processed_data/'
behav_path = os.path.join(behav_dir, 'df_all_pca_N53_filtered_sleep_motion.csv')
df_all = pd.read_csv(behav_path)

df_AUD = df_all.drop_duplicates(subset=['subjID'])
df_AUD = df_AUD[['subjID', 'PC1_AUD', 'DSM.5_score']].reset_index(drop = True)

print(f'N of subject from behavioral data: {len(df_AUD)}')




################################################################################################
# Number of time windows
tmp_roi = roi_list[0]

roi_file = os.path.join(file_dir, tmp_roi)
with open(roi_file, 'rb') as f:
    similarity_dict_tmp_roi = pickle.load(f)
    
# tmp_key = list(similarity_dict[tmp_roi].keys())[0]
TW_list = list(similarity_dict_tmp_roi.keys())
TW_list = natsorted(TW_list)
print(len(TW_list))

print(' ')
print('====================================================')
print('Create group-wise dynamic ISC time-course')
print('====================================================')
print(' ')

# pairwise ISC (of each pair) 
df_ISC_all = {}
for roi in roi_list: 
    df_twin_ISC_pairs = {}

    
    roi_file = os.path.join(file_dir, roi)
    with open(roi_file, 'rb') as f:
        roi_weightmap_similarity = pickle.load(f)

    
    for s1, sub1 in enumerate(subj_list): 
        for s2, sub2 in enumerate(subj_list[s1 + 1:], start = s1 + 1): # Start from si to avoid redundant pairs  
            tmp_pair = pd.DataFrame() 
            tmp_pair['TW'] = roi_weightmap_similarity.keys() 
            tmp_pair['pairwise_ISC'] = [roi_weightmap_similarity[tw][s1,s2] for tw in roi_weightmap_similarity.keys()]
            df_twin_ISC_pairs[f'{s1}_{s2}'] = tmp_pair
    roi_label = roi.split(f'N{nsubj}_')[1].replace('_cleaned.pkl', '')
    df_ISC_all[roi_label] = df_twin_ISC_pairs
    print(roi_label)

mov_list = [int(i.split('_')[0].replace('mov', '')) for i in np.unique(df_twin_ISC_pairs['0_1']['TW'])]



# ---
# ## 2. Features from videos

print(' ')
print('====================================================')
print('Extract Features')
print('====================================================')
print(' ')

def extract_twin_features(DATAFRAME, mov_list, feature_list, wsize):
    df_twin_features = pd.DataFrame(columns=['TW'] + feature_list)
    c = 0 
    for mov in mov_list: 
        print(mov)
        df_tmp_mov = DATAFRAME[DATAFRAME['movie'] == mov]
        
        nT_rows = len(df_tmp_mov.index)
        nT_TR = len(np.unique(df_tmp_mov['TR']))
        print(f'  - Total duration: {nT_rows} frames ({nT_TR} TR)')
    
        Nwin = nT_TR - wsize # This would be the number of iteration done 
        ts = df_tmp_mov[['TR'] + feature_list] 
        
        # Extract time-series
        for ii in range(Nwin): 
            # get the starting and the last TR of the time window 
            TR_st = ii 
            TR_end = ii + wsize 
            
            # get the index that corresponds to TR 
            index_st = ts[ts['TR'] == TR_st].index[0] 
            index_end = ts[ts['TR'] == TR_end -1].index[-1]
            
            for ft in feature_list: 
                # ts = df_tmp_mov[[ft, 'TR']]    
                vals = ts.loc[index_st: index_end, ft] # values that goes into a single time window 
                if vals.empty: 
                    print('      ', ft, ii) 
                    print('      ', TR_st, TR_end, index_st, index_end)
                vals_avg = np.mean(vals) # average the value for that time window 
                df_twin_features.loc[c, 'TW'] = f'{mov}_TW_{ii}'
                df_twin_features.loc[c, ft] = vals_avg
            
            c = c + 1
    return(df_twin_features)

# Load data
data_path = '/data2/project_alcohol_dtx/movie_watching_output/video_features/all_video_features_motions_7rater_avg.csv'
df_video_features = pd.read_csv(data_path)
TR = 2
df_video_features['TR'] = [(i * 0.001) //TR for i in df_video_features['time_msec']] # create column for TR 

mov_list = list(np.unique(df_video_features['movie']))
mov_list = natsorted(mov_list)

step_size = 1 #TR

print(f'window size: {wsize} TR')
print(f'step_size: {step_size} TR')


DATAFRAME = df_video_features
feature_list = ['alcohol_motion', 'food_motion']
print('\nExtract Video features')
df_twin_features = extract_twin_features(DATAFRAME, mov_list, feature_list, wsize)

# ----
# ## 3. Low-level features from videos 

# Low-level features from videos 
data_dir = '/data2/project_alcohol_dtx/movie_watching_output/low_level_features/'
filename = 'low_level_pliers_auditory.csv'
df_zscored_audit = pd.read_csv(os.path.join(data_dir, filename))
TR = 2
df_zscored_audit['TR'] = [i//TR for i in df_zscored_audit['onset']] # create column [sec => TR ]


filename = 'low_level_pliers_visual.csv'
df_zscored_visual = pd.read_csv(os.path.join(data_dir, filename))
df_zscored_visual['TR'] = [i//TR for i in df_zscored_visual['onset']] # create column [sec => TR ]

AUDIT_list = ['rms', 'zero_crossing_rate', 'spectral_centroid']
VISUAL_list = ['brightness', 'vibrance', 'total_flow']

AUDIT_list = [i + '_zscored' for i in AUDIT_list]
VISUAL_list = [i + '_zscored' for i in VISUAL_list]

DATAFRAME = df_zscored_audit
feature_list = AUDIT_list
print('\nExtract Low-level Auditory features')

df_twin_ll_audit = extract_twin_features(DATAFRAME, mov_list, feature_list, wsize)

print('\nExtract Low-level Visual features')
DATAFRAME = df_zscored_visual
feature_list = VISUAL_list
df_twin_ll_visual = extract_twin_features(DATAFRAME, mov_list, feature_list, wsize)

df_twin_ll_concat = pd.merge(df_twin_ll_audit, df_twin_ll_visual, on = 'TW', how = 'inner')




# --- # --- # --- # --- # --- # --- # --- # --- # --- # --- # --- # --- # --- # --- # --- # --- 
# ## 4) Run regression model
import random
import statsmodels.api as sm
from sklearn.utils import check_random_state
from joblib import Parallel, delayed

def circle_shift(data, random_state=None):
    """Circle shift data for each feature

    Args:

        data: time series (1D or 2D). If 2D, then must be observations by features
        random_state: (int, None, or np.random.RandomState) Initial random seed (default: None)

    Returns:

        shifted data

    """
    random_state = check_random_state(random_state)
    data = np.array(data)
    if len(data.shape) == 1:
        shift = random_state.choice(np.arange(len(data)), replace=False)
        shifted = np.concatenate((data[-shift:], data[:-shift]))
    else:
        shift = random_state.choice(
            np.arange(data.shape[0]), size=data.shape[1], replace=False
        )
        shifted = np.array(
            [
                np.concatenate([data[-int(s) :, int(d)], data[: -int(s), int(d)]])
                for d, s in zip(range(data.shape[1]), shift)
            ]
        ).T
    return shifted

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

def run_regression_model_motion(df_regressors):
    y = df_regressors['pairwise_ISC']
    X_cols = ['alcohol_motion', 'food_motion',
              'rms_zscored', 'spectral_centroid_zscored', 'brightness_zscored', 'vibrance_zscored', 'total_flow_zscored']
    
    X_df = df_regressors[X_cols]
    X_df = X_df.apply(pd.to_numeric, errors='coerce') # make values numeric
    
    
    X = sm.add_constant(X_df) # add constant term for intercept 
    
    # Fit the regression model 
    model = sm.OLS(y, X).fit() 
    
    # Get results 
    coefficients = model.params
    # parametric_p_values = model.pvalues
    rlt = pd.DataFrame({'coefficient': coefficients})
    return(rlt) 


pairs = list(df_twin_ISC_pairs.keys())
print(f'number of pairs: {len(pairs)}')

def process_pair(df_twin_ISC_pairs, pair, roi, total_roi, roi_num):
    print(f'[{roi_num}/{total_roi}] {roi}: processing {pair}')
    # Prepare data
    ts_neural = df_twin_ISC_pairs[pair].dropna().reset_index(drop=True)
    df_regressors = pd.merge(ts_neural, df_twin_features, on='TW', how='inner')
    df_regressors = pd.merge(df_regressors, df_twin_ll_concat, on='TW', how='inner')

    # Run regression model
    rlt = run_regression_model_motion(df_regressors)

    return pair, rlt


# save dir
save_dir = f'/data2/project_alcohol_dtx/movie_watching_output/{ROI}/7_0_dynamic_ISC_regression'

if not os.path.isdir(save_dir):
    os.mkdir(save_dir)
    print(f'{save_dir} created')
    
# Set up parallel processing
roi_label_list =  [roi.split(f'N{nsubj}_')[1].replace('_cleaned.pkl', '') for roi in roi_list]
for ri, roi in enumerate(roi_label_list): 
    print()
    print(f'[{ri + 1}/{len(roi_list)}] {roi}')
    roi_num = ri + 1
    total_roi = len(roi_label_list)
    
    df_twin_ISC_pairs = df_ISC_all[roi]
    results = Parallel(n_jobs=num_cores)(
        delayed(process_pair)(df_twin_ISC_pairs, pair, roi, total_roi, roi_num) for pair in pairs
    )

    rlt_dict = {pair: rlt for pair, rlt in results} 

    # save results 
    savename = f'{output_prefix}_{ROI}_dynamicISC_pairwise_regression_motions_{roi}.pickle'
    savepath = os.path.join(save_dir, savename)
    
    print(f'<rlt_dict> saved in {savepath}')
    with open(savepath, 'wb') as f:
        pickle.dump(rlt_dict, f)


print('DONE!')


