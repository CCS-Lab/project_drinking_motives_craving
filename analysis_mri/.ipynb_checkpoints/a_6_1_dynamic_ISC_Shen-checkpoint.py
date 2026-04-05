# ## Dynamic temporal ISC (whole-brain, Outliers removed; OLrm) 

# ref: https://github.com/hyssong/NarrativeEngagement/blob/main/code/analysis/dynISC.m (By Hayoung Song) 

# - Check 'movie_order' to make it work for all data 
# - reversed: (ALC036 ~ , 2024.02.07 collected~)

# _Mina Kwon_

# ### ** Input **
# * Used exact movie onset interpolation
# * Input dir: `/data2/project_alcohol_dtx/movie_watching_output/NCS_weightmap`
# * Input file: `b_6_0_NCS_weightmap_dynamicISC_lag-2TR_N34_WS10_OLrm.pkl` _under each ROI folder_

import os
import glob
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from scipy.stats import pearsonr, spearmanr
import pickle


#######
input_prefix = 'a_6_0'
output_prefix = 'a_6_1'
ROI = 'shen_2mm_268_to_3mm'


# Call Subj_list
subj_list_dir = './subject_list/'
df_neural = pd.read_csv(os.path.join(subj_list_dir, 'neural_subj_list_N53.csv'))
subj_list_neural = df_neural['subjID']
print(f'neural: N = {len(subj_list_neural)}')
subj_list = subj_list_neural
nsubj = len(subj_list)
LAG = 2
wsize = 10


data_dir = '/data2/project_alcohol_dtx/movie_watching_output/shen_2mm_268_to_3mm/'
# filename = 'ALL_NCS_weightmap_craving_wmapN99_boot10K_interpolated_padding-5TR_lag-2TR_N37_timewindow.pkl'
filename = f'{input_prefix}_{ROI}_dynamicISC_lag-{LAG}TR_N{nsubj}_WS{wsize}_OLrm.pkl'
data_path = os.path.join(data_dir, filename)


# save_dir 
save_dir = os.path.join(data_dir, '6_1_dynamic_ISC/')
if not os.path.isdir(save_dir):
    os.mkdir(save_dir)
    

# load the dictionary (pickle file )
print('loading data...') 
with open(data_path, 'rb') as f:
    tcwin_dict = pickle.load(f)


roi_list = list(tcwin_dict.keys())
# roi_list = roi_list[183:] # 184~
roi_list = roi_list[152:] # 153~
print(f'roi_list: {roi_list}')

subj_list = list(tcwin_dict[roi_list[0]].keys())
print(f'subj_list: N = {len(subj_list)}') # outliers already excluded in the dataframe


# ---
# ## 0. Functions for permutation testing (circle shift) 
# * These functions are copied from https://nltools.org/_modules/nltools/stats.html and modified by Mina Kwon 

from sklearn.utils import check_random_state
from joblib import Parallel, delayed

def correlation(data1, data2, metric="pearson"):
    """This function calculates the correlation between data1 and data2

    Args:
        data1: (np.array) x
        data2: (np.array) y
        metric: (str) type of correlation ["spearman" or "pearson" or "kendall"]
    Returns:
        r: (np.array) correlations
        p: (float) p-value

    """
    if metric == "spearman":
        func = spearmanr
    elif metric == "pearson":
        func = pearsonr
    elif metric == "kendall":
        func = kendalltau
    else:
        raise ValueError('metric must be "spearman" or "pearson" or "kendall"')
    return func(data1, data2)[0] # only correlation coefficient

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



# ---
# ## 1. LOO temporal ISC 
import re
from scipy.signal import convolve
wsize = 10 #TR 
step_size = 1 #TR
nR = len(roi_list)

print(f'Time window       : {wsize} TR')
print(f'Step size         : {step_size} TR')
print(f'Number of ROI     : {nR}')

# Function to extract numeric part from string
def extract_number(s):
    return int(''.join(filter(str.isdigit, s)))


# Define parameters for permutation testing 
n_jobs = -1 # This means number of cores to use 
random_state = 2024
random_state = check_random_state(random_state)


## Run parallel!
import itertools
from multiprocessing import Pool, Manager
from joblib import Parallel, delayed, parallel_backend
from tqdm import tqdm

c = 0
for s1, sub1 in enumerate(subj_list): 
    for s2, sub2 in enumerate(subj_list[s1 + 1:], start = s1 + 1): #
        c = c+1
total_iteration = c

                       
def process_dynamic_ISC_tw(tw, s1, s2, df_sub1, df_sub2, roi, subj_list): 
    time_series1  = df_sub1[tw]
    time_series2  = df_sub2[tw]

    # Get pearson correlation 
    corr = correlation(time_series1, time_series2, metric = 'pearson')
    
    return(tw, corr)

NUM_CORE = 16

for r, roi in enumerate(roi_list): 
    print(f"Processing ROI {r + 1}/{len(roi_list)}: {roi}")
    
    # similarity_dict = {}
    similarity_dict_roi = {}
    
    
    c = 0
    for s1, sub1 in enumerate(subj_list): 
        for s2, sub2 in enumerate(subj_list[s1 + 1:], start = s1 + 1): # Start from si to avoid redundant pairs  
            print(f'  - [ROI {r+1}/{len(roi_list)}] processing pairwise ISC [{c}/{total_iteration}]: {sub1} & {sub2} ({s1}, {s2})')
            c = c+1
            # filter data - math the number of moviews to a shorter one (due to outliers)
            dict_sub1 = tcwin_dict[roi][sub1]
            dict_sub2 = tcwin_dict[roi][sub2]
            mov_list = sorted(set(dict_sub1.keys()) & set(dict_sub2.keys()), key = extract_number) #reverse=False)
            dict_sub1 = {key: dict_sub1[key] for key in mov_list}
            dict_sub2 = {key: dict_sub2[key] for key in mov_list}
            
            # extract time-series for the subect pair
            for mi, mov in enumerate(mov_list): 
#                 print(mi, mov)
                df_sub1 = dict_sub1[mov]
                df_sub2 = dict_sub2[mov]                
                
                for tw in df_sub1.columns:
                    if tw not in similarity_dict_roi: 
                        similarity_dict_roi[tw] = np.full((len(subj_list), len(subj_list)), np.nan) # This way, pairs with excluded movies will have nan values for the similarity

                
                if len(df_sub1.columns) != len(df_sub2.columns):
                    print(' *** CHECK COLUMN LENGTHS *** ')
                else: 
#                     for tw in df_sub1.columns: 
#                         similarity_dict[roi][tw][s1, s2], nonparametric_pval[roi][tw][s1, s2] = process_dynamic_ISC_tw(tw, s1, s2, df_sub1, df_sub2, roi, subj_list, n_permute)


                    # Parallelize the loop over columns of df_sub1
                    results = Parallel(n_jobs=NUM_CORE)(
                        delayed(process_dynamic_ISC_tw)(tw, s1, s2, df_sub1, df_sub2, roi, subj_list)
                        for tw in df_sub1.columns
                    )  
        
                    # Unpack the results and update similarity_dict_roi and nonparametric_pval
                for result in results:
                    tw, similarity = result
                    similarity_dict_roi[tw][s1, s2] = similarity


    # save the neural similarity dictionary 
    savename = f'{output_prefix}_{ROI}_dynamicISC_pairwise_N{nsubj}_{roi}.pkl'
    savepath = os.path.join(save_dir, savename)
    print(f'<similarity_dict_roi> saved in {savepath}')
    with open(savepath, 'wb') as f:
        pickle.dump(similarity_dict_roi, f)

print('========================================================')
print('DONE!')
print('========================================================')
    
    