import os
import numpy as np
from scipy.stats import pearsonr, spearmanr
from sklearn.linear_model import LinearRegression
from sklearn.utils import check_random_state
import random
import pandas as pd
from tqdm import tqdm
import pickle
import json


random_state = 2024
random_state = check_random_state(random_state)

SHUFFLE = 'neural'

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

# def run_permutation_test1(shared_data, node, NEURAL_DATA_node, BEHAV_NN, BEHAV_ANNAK, N_PERMUTE, SHUFFLE, SH_behav_rank, SH_roi_data):
def flatten_rmzero(MAT):
    flat_MAT = MAT.flatten() 
    non_zero_mask = flat_MAT != 0
    flat_MAT_non_zero = flat_MAT[non_zero_mask]
    return(flat_MAT_non_zero)

# flatten_rmzero is outdated... it removes meaningful zero as well => SHOULD USE THIS. BUT JUST KEPT THE FUNCTION FOR THE OLD CODES USING THAT FUNCTION... 
def flatten_upper_triangle(MAT):
    upper_tri_indices = np.triu_indices_from(MAT, k=1)  # k=1 to exclude diagonal
    # Extract the elements using these indices
    return MAT[upper_tri_indices]



def regression_model(Y, X1, X2, Y_label, X1_label, X2_label): 
    ##### flatten & remove zero from matrices #####
    
    Y = flatten_upper_triangle(Y)
    X1 = flatten_upper_triangle(X1)
    X2 = flatten_upper_triangle(X2)
    
    ##### Run regression model ##### 
    reg_rlt = {} 

    # Create a design matrix with main effects and interaction term
    design_matrix = np.column_stack((np.ones_like(X1), X1, X2, X1 * X2))

    # Create a linear regression model
    model = LinearRegression()

    # Fit the model to the data
    model.fit(design_matrix, Y)

    # save results 
    reg_rlt['B_intercept'] = model.intercept_
    reg_rlt[f'B_{X1_label}'] = model.coef_[1]
    reg_rlt[f'B_{X2_label}'] = model.coef_[2]
    reg_rlt[f'B_{X1_label}*{X2_label}'] = model.coef_[3]

    return(reg_rlt)
    
def run_permutation_test(node, 
                          Y, X1, X2, Y_label, X1_label, X2_label,
                          N_PERMUTE, SHUFFLE, SH_roi_data, subj_list):
    
    print(f'processing node {node}...')
    n_subj = len(subj_list)
    #### run regression model for model1 (Y ~ X1 + X2 + X1 * X2) ####     
    beta_coef = regression_model(Y, X1, X2, Y_label, X1_label, X2_label)
    
    #### Non-parametric permutation testing for the correlation coefficient ####
    node_permuted_beta_coef_0 = []
    node_permuted_beta_coef_1 = []
    node_permuted_beta_coef_2 = []
    node_permuted_beta_coef_3 = []    
    for n in tqdm(range(N_PERMUTE)):
        # print(f'  {n+1}/{N_PERMUTE} permuting...')
        if SHUFFLE == 'neural':
            SH_cols = list(SH_roi_data.columns)
            random.shuffle(SH_cols)
            SH_roi_data.columns = SH_cols # re-assign the shuffled subject name 
            
            SH_neural_similarity = np.zeros((n_subj, n_subj))
            for s1, sub1 in enumerate(subj_list): 
                for s2, sub2 in enumerate(subj_list[s1 + 1:], start = s1 + 1): # Start from si to avoid redundant pairs
                    
                    SH_roi_data_filtered = SH_roi_data[[sub1, sub2]].dropna(axis = 0) # Just drop the rows with any nan! 
                    time_series1  = SH_roi_data_filtered[sub1]
                    time_series2  = SH_roi_data_filtered[sub2]

                    # Get corr for shuffled neural similarity matrix
                    corr = correlation(time_series1, time_series2, metric = 'pearson')
                    SH_neural_similarity[s1, s2] = corr
    
            ### get r value with the shuffled data     
            shuffled_Y = SH_neural_similarity
        else: 
             raise ValueError('SHUFFLE should be set to neural. If you want anything else, modify the function!')

        # run regression model with the shuffled Y data 
        permuted_rlt = regression_model(shuffled_Y, X1, X2, Y_label, X1_label, X2_label)
        # save results (each value 1 permutation, total N_PERMUTE values each)
        node_permuted_beta_coef_0.append(permuted_rlt['B_intercept'])
        node_permuted_beta_coef_1.append(permuted_rlt[f'B_{X1_label}'])
        node_permuted_beta_coef_2.append(permuted_rlt[f'B_{X2_label}'])
        node_permuted_beta_coef_3.append(permuted_rlt[f'B_{X1_label}*{X2_label}'])

    p_val = {'p_intercept': _calc_pvalue(node_permuted_beta_coef_0, beta_coef['B_intercept'], tail = 2),
              f'p_{X1_label}': _calc_pvalue(node_permuted_beta_coef_1, beta_coef[f'B_{X1_label}'], tail = 2),
              f'p_{X2_label}': _calc_pvalue(node_permuted_beta_coef_2, beta_coef[f'B_{X2_label}'], tail = 2),
              f'p_{X1_label}*{X2_label}': _calc_pvalue(node_permuted_beta_coef_3, beta_coef[f'B_{X1_label}*{X2_label}'], tail = 2)}
                      
    return(beta_coef, node_permuted_beta_coef_0, node_permuted_beta_coef_1, node_permuted_beta_coef_2, node_permuted_beta_coef_3, p_val)


def run_regression_model(X1, X2, Y, X1_label, X2_label, Y_label, 
                         ROI, N_PERMUTE, label, 
                         neural_similarity_ROIS, roi_data_ALL, roi_data_ALL_label,
                         subj_list, savedir, roi_list, SHUFFLE = SHUFFLE):
## Run regression model with permutation testing
    # Initialize dictionaries to store results
    beta_coef = {}#manager.dict()
    permuted_r_beta_coef_0 = {}#manager.dict()
    permuted_r_beta_coef_1 = {}#manager.dict()
    permuted_r_beta_coef_2 = {}#manager.dict()
    permuted_r_beta_coef_3 = {}#manager.dict()
    p_val = {} #manager.dict()
    
    for node in range(len(roi_list)):
        Y = neural_similarity_ROIS[node]
        Y_label = f'neural_node_{node}'
        SH_roi_data = roi_data_ALL[node]
        beta_coef[node], permuted_r_beta_coef_0[node], permuted_r_beta_coef_1[node], permuted_r_beta_coef_2[node], permuted_r_beta_coef_3[node], p_val[node] = run_permutation_test(node, Y, X1, X2, Y_label, X1_label, X2_label, N_PERMUTE, SHUFFLE, SH_roi_data, subj_list)
    
    # Save results
    df_rlt = pd.DataFrame()
    for n in range(len(roi_list)): 
        df_rlt.loc[n, 'ROI'] = roi_data_ALL_label[n]
        
        df_rlt.loc[n, 'B_intercept'] = beta_coef[n]['B_intercept']
        df_rlt.loc[n, f'B_{X1_label}'] = beta_coef[n][f'B_{X1_label}']
        df_rlt.loc[n, f'B_{X2_label}'] = beta_coef[n][f'B_{X2_label}']
        df_rlt.loc[n, f'B_{X1_label}*{X2_label}'] = beta_coef[n][f'B_{X1_label}*{X2_label}']
        
        df_rlt.loc[n, 'p_intercept'] = p_val[n]['p_intercept']
        df_rlt.loc[n, f'p_{X1_label}'] = p_val[n][f'p_{X1_label}']
        df_rlt.loc[n, f'p_{X2_label}'] = p_val[n][f'p_{X2_label}']
        df_rlt.loc[n, f'p_{X1_label}*{X2_label}'] = p_val[n][f'p_{X1_label}*{X2_label}']
    
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}_permute{N_PERMUTE}_N{len(subj_list)}.csv'
    savepath = os.path.join(savedir, savename)
    print(f'<df_rlf> saved as {savepath}')
    df_rlt.to_csv(savepath, index= 0)
    
    # Save permuted values as json file 
    
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}-permutedBeta0_{N_PERMUTE}permuted_N{len(subj_list)}.json'
    savepath = os.path.join(savedir, savename)
    with open(savepath, 'w') as f:
        json.dump(permuted_r_beta_coef_0, f)
        
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}-permutedBeta1_{N_PERMUTE}permuted_N{len(subj_list)}.json'
    savepath = os.path.join(savedir, savename)
    with open(savepath, 'w') as f:
        json.dump(permuted_r_beta_coef_1, f)
        
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}-permutedBeta2_{N_PERMUTE}permuted_N{len(subj_list)}.json'
    savepath = os.path.join(savedir, savename)
    with open(savepath, 'w') as f:
        json.dump(permuted_r_beta_coef_2, f)
        
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}-permutedBeta3_{N_PERMUTE}permuted_N{len(subj_list)}.json'
    savepath = os.path.join(savedir, savename)
    with open(savepath, 'w') as f:
        json.dump(permuted_r_beta_coef_3, f)



########################################################################################
# without interaction term 
########################################################################################

def regression_model_woIT(Y, X1, X2, Y_label, X1_label, X2_label): 
    ##### flatten & remove zero from matrices #####
    
    Y = flatten_upper_triangle(Y)
    X1 = flatten_upper_triangle(X1)
    X2 = flatten_upper_triangle(X2)
    
    ##### Run regression model ##### 
    reg_rlt = {} 

    # Create a design matrix with main effects and interaction term
    design_matrix = np.column_stack((np.ones_like(X1), X1, X2))

    # Create a linear regression model
    model = LinearRegression()

    # Fit the model to the data
    model.fit(design_matrix, Y)

    # save results 
    reg_rlt['B_intercept'] = model.intercept_
    reg_rlt[f'B_{X1_label}'] = model.coef_[1]
    reg_rlt[f'B_{X2_label}'] = model.coef_[2]

    return(reg_rlt)


def run_permutation_test_woIT(node, 
                              Y, X1, X2, Y_label, X1_label, X2_label,
                              N_PERMUTE, SHUFFLE, SH_roi_data, subj_list):
    
    print(f'processing node {node}...')
    n_subj = len(subj_list)
    #### run regression model for model1 (Y ~ X1 + X2 + X1 * X2) ####     
    beta_coef = regression_model_woIT(Y, X1, X2, Y_label, X1_label, X2_label)
    
    #### Non-parametric permutation testing for the correlation coefficient ####
    node_permuted_beta_coef_0 = []
    node_permuted_beta_coef_1 = []
    node_permuted_beta_coef_2 = []
    
    for n in tqdm(range(N_PERMUTE)):
        # print(f'  {n+1}/{N_PERMUTE} permuting...')
        if SHUFFLE == 'neural':
            SH_cols = list(SH_roi_data.columns)
            random.shuffle(SH_cols)
            SH_roi_data.columns = SH_cols # re-assign the shuffled subject name 
            
            SH_neural_similarity = np.zeros((n_subj, n_subj))
            for s1, sub1 in enumerate(subj_list): 
                for s2, sub2 in enumerate(subj_list[s1 + 1:], start = s1 + 1): # Start from si to avoid redundant pairs
                    
                    SH_roi_data_filtered = SH_roi_data[[sub1, sub2]].dropna(axis = 0) # Just drop the rows with any nan! 
                    time_series1  = SH_roi_data_filtered[sub1]
                    time_series2  = SH_roi_data_filtered[sub2]

                    # Get corr for shuffled neural similarity matrix
                    corr = correlation(time_series1, time_series2, metric = 'pearson')
                    SH_neural_similarity[s1, s2] = corr
    
            ### get r value with the shuffled data     
            shuffled_Y = SH_neural_similarity
        else: 
             raise ValueError('SHUFFLE should be set to neural. If you want anything else, modify the function!')

        # run regression model with the shuffled Y data 
        permuted_rlt = regression_model_woIT(shuffled_Y, X1, X2, Y_label, X1_label, X2_label)
        # save results (each value 1 permutation, total N_PERMUTE values each)
        node_permuted_beta_coef_0.append(permuted_rlt['B_intercept'])
        node_permuted_beta_coef_1.append(permuted_rlt[f'B_{X1_label}'])
        node_permuted_beta_coef_2.append(permuted_rlt[f'B_{X2_label}'])

    p_val = {'p_intercept': _calc_pvalue(node_permuted_beta_coef_0, beta_coef['B_intercept'], tail = 2),
              f'p_{X1_label}': _calc_pvalue(node_permuted_beta_coef_1, beta_coef[f'B_{X1_label}'], tail = 2),
              f'p_{X2_label}': _calc_pvalue(node_permuted_beta_coef_2, beta_coef[f'B_{X2_label}'], tail = 2)}
                      
    return(beta_coef, node_permuted_beta_coef_0, node_permuted_beta_coef_1, node_permuted_beta_coef_2, p_val)
    
def run_regression_model_woIT(X1, X2, Y, X1_label, X2_label, Y_label, 
                         ROI, N_PERMUTE, label, 
                         neural_similarity_ROIS, roi_data_ALL, roi_data_ALL_label,
                         subj_list, savedir, roi_list, SHUFFLE = SHUFFLE):
## Run regression model with permutation testing
    # Initialize dictionaries to store results
    beta_coef = {}#manager.dict()
    permuted_r_beta_coef_0 = {}#manager.dict()
    permuted_r_beta_coef_1 = {}#manager.dict()
    permuted_r_beta_coef_2 = {}#manager.dict()
    p_val = {} #manager.dict()
    
    for node in range(len(roi_list)):
        Y = neural_similarity_ROIS[node]
        Y_label = f'neural_node_{node}'
        SH_roi_data = roi_data_ALL[node]
        beta_coef[node], permuted_r_beta_coef_0[node], permuted_r_beta_coef_1[node], permuted_r_beta_coef_2[node], p_val[node] = run_permutation_test_woIT(node, Y, X1, X2, Y_label, X1_label, X2_label, N_PERMUTE, SHUFFLE, SH_roi_data, subj_list)
        
    # Save results
    df_rlt = pd.DataFrame()
    for n in range(len(roi_list)): 
        df_rlt.loc[n, 'ROI'] = roi_data_ALL_label[n]
        
        df_rlt.loc[n, 'B_intercept'] = beta_coef[n]['B_intercept']
        df_rlt.loc[n, f'B_{X1_label}'] = beta_coef[n][f'B_{X1_label}']
        df_rlt.loc[n, f'B_{X2_label}'] = beta_coef[n][f'B_{X2_label}']
        
        df_rlt.loc[n, 'p_intercept'] = p_val[n]['p_intercept']
        df_rlt.loc[n, f'p_{X1_label}'] = p_val[n][f'p_{X1_label}']
        df_rlt.loc[n, f'p_{X2_label}'] = p_val[n][f'p_{X2_label}']
    
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}_permute{N_PERMUTE}_N{len(subj_list)}_woIT.csv'
    savepath = os.path.join(savedir, savename)
    print(f'<df_rlf> saved as {savepath}')
    df_rlt.to_csv(savepath, index= 0)
    df_rlt
    
    # Save permuted values as json file 
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}-permutedBeta0_{N_PERMUTE}permuted_N{len(subj_list)}_woIT.json'
    savepath = os.path.join(savedir, savename)
    with open(savepath, 'w') as f:
        json.dump(permuted_r_beta_coef_0, f)
        
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}-permutedBeta1_{N_PERMUTE}permuted_N{len(subj_list)}_woIT.json'
    savepath = os.path.join(savedir, savename)
    with open(savepath, 'w') as f:
        json.dump(permuted_r_beta_coef_1, f)
        
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}-permutedBeta2_{N_PERMUTE}permuted_N{len(subj_list)}_woIT.json'
    savepath = os.path.join(savedir, savename)
    with open(savepath, 'w') as f:
        json.dump(permuted_r_beta_coef_2, f)





########################################################################################
# 3 variables!
########################################################################################
def regression_model_3var(Y, X1, X2, X3, Y_label, X1_label, X2_label, X3_label): 
    ##### Flatten & remove zero from matrices #####
    Y = flatten_upper_triangle(Y)
    X1 = flatten_upper_triangle(X1)
    X2 = flatten_upper_triangle(X2)
    X3 = flatten_upper_triangle(X3)
    
    ##### Run regression model ##### 
    reg_rlt = {} 

    # Create a design matrix with main effects, two-way interaction terms, and the three-way interaction term
    design_matrix = np.column_stack((
        np.ones_like(X1),  # Intercept
        X1,                # Main effect of X1
        X2,                # Main effect of X2
        X3,                # Main effect of X3
        X1 * X2,           # Two-way interaction: X1 * X2
        X1 * X3,           # Two-way interaction: X1 * X3
        X2 * X3,           # Two-way interaction: X2 * X3
        X1 * X2 * X3       # Three-way interaction: X1 * X2 * X3
    ))

    # Create a linear regression model
    model = LinearRegression()

    # Fit the model to the data
    model.fit(design_matrix, Y)

    # Save results 
    reg_rlt['B_intercept'] = model.intercept_
    reg_rlt[f'B_{X1_label}'] = model.coef_[1]
    reg_rlt[f'B_{X2_label}'] = model.coef_[2]
    reg_rlt[f'B_{X3_label}'] = model.coef_[3]
    reg_rlt[f'B_{X1_label}*{X2_label}'] = model.coef_[4]
    reg_rlt[f'B_{X1_label}*{X3_label}'] = model.coef_[5]
    reg_rlt[f'B_{X2_label}*{X3_label}'] = model.coef_[6]
    reg_rlt[f'B_{X1_label}*{X2_label}*{X3_label}'] = model.coef_[7]

    return reg_rlt

def run_permutation_test_3var(node, 
                         Y, X1, X2, X3, Y_label, X1_label, X2_label, X3_label,
                         N_PERMUTE, SHUFFLE, SH_roi_data, subj_list):
    
    print(f'processing node {node}...')
    n_subj = len(subj_list)
    
    #### run regression model for model (Y ~ X1 + X2 + X3 + X1*X2 + X1*X3 + X2*X3 + X1*X2*X3) ####     
    beta_coef = regression_model_3var(Y, X1, X2, X3, Y_label, X1_label, X2_label, X3_label)
    
    #### Non-parametric permutation testing for the regression coefficients ####
    node_permuted_beta_coef_0 = []
    node_permuted_beta_coef_1 = []
    node_permuted_beta_coef_2 = []
    node_permuted_beta_coef_3 = []
    node_permuted_beta_coef_4 = []
    node_permuted_beta_coef_5 = []
    node_permuted_beta_coef_6 = []
    node_permuted_beta_coef_7 = []
    
    for n in tqdm(range(N_PERMUTE)):
        if SHUFFLE == 'neural':
            SH_cols = list(SH_roi_data.columns)
            random.shuffle(SH_cols)
            SH_roi_data.columns = SH_cols  # re-assign the shuffled subject names
            
            SH_neural_similarity = np.zeros((n_subj, n_subj))
            for s1, sub1 in enumerate(subj_list): 
                for s2, sub2 in enumerate(subj_list[s1 + 1:], start=s1 + 1):
                    SH_roi_data_filtered = SH_roi_data[[sub1, sub2]].dropna(axis=0)
                    time_series1  = SH_roi_data_filtered[sub1]
                    time_series2  = SH_roi_data_filtered[sub2]

                    # Get corr for shuffled neural similarity matrix
                    corr = correlation(time_series1, time_series2, metric='pearson')
                    SH_neural_similarity[s1, s2] = corr
    
            ### get r value with the shuffled data     
            shuffled_Y = SH_neural_similarity
        else: 
            raise ValueError('SHUFFLE should be set to neural. If you want anything else, modify the function!')

        # run regression model with the shuffled Y data 
        permuted_rlt = regression_model_3var(shuffled_Y, X1, X2, X3, Y_label, X1_label, X2_label, X3_label)

        # save results for each permutation
        node_permuted_beta_coef_0.append(permuted_rlt['B_intercept'])
        node_permuted_beta_coef_1.append(permuted_rlt[f'B_{X1_label}'])
        node_permuted_beta_coef_2.append(permuted_rlt[f'B_{X2_label}'])
        node_permuted_beta_coef_3.append(permuted_rlt[f'B_{X3_label}'])
        node_permuted_beta_coef_4.append(permuted_rlt[f'B_{X1_label}*{X2_label}'])
        node_permuted_beta_coef_5.append(permuted_rlt[f'B_{X1_label}*{X3_label}'])
        node_permuted_beta_coef_6.append(permuted_rlt[f'B_{X2_label}*{X3_label}'])
        node_permuted_beta_coef_7.append(permuted_rlt[f'B_{X1_label}*{X2_label}*{X3_label}'])

    # Calculate p-values for each coefficient
    p_val = {
        'p_intercept': _calc_pvalue(node_permuted_beta_coef_0, beta_coef['B_intercept'], tail=2),
        f'p_{X1_label}': _calc_pvalue(node_permuted_beta_coef_1, beta_coef[f'B_{X1_label}'], tail=2),
        f'p_{X2_label}': _calc_pvalue(node_permuted_beta_coef_2, beta_coef[f'B_{X2_label}'], tail=2),
        f'p_{X3_label}': _calc_pvalue(node_permuted_beta_coef_3, beta_coef[f'B_{X3_label}'], tail=2),
        f'p_{X1_label}*{X2_label}': _calc_pvalue(node_permuted_beta_coef_4, beta_coef[f'B_{X1_label}*{X2_label}'], tail=2),
        f'p_{X1_label}*{X3_label}': _calc_pvalue(node_permuted_beta_coef_5, beta_coef[f'B_{X1_label}*{X3_label}'], tail=2),
        f'p_{X2_label}*{X3_label}': _calc_pvalue(node_permuted_beta_coef_6, beta_coef[f'B_{X2_label}*{X3_label}'], tail=2),
        f'p_{X1_label}*{X2_label}*{X3_label}': _calc_pvalue(node_permuted_beta_coef_7, beta_coef[f'B_{X1_label}*{X2_label}*{X3_label}'], tail=2)
    }
                      
    return beta_coef, node_permuted_beta_coef_0, node_permuted_beta_coef_1, node_permuted_beta_coef_2, node_permuted_beta_coef_3, node_permuted_beta_coef_4, node_permuted_beta_coef_5, node_permuted_beta_coef_6, node_permuted_beta_coef_7, p_val


def run_regression_model_3var(X1, X2, X3, Y, X1_label, X2_label, X3_label, Y_label, 
                              ROI, N_PERMUTE, label, 
                              neural_similarity_ROIS, roi_data_ALL, roi_data_ALL_label,
                              subj_list, savedir, roi_list, SHUFFLE = SHUFFLE):
    ## Run regression model with permutation testing
    # Initialize dictionaries to store results
    beta_coef = {}
    permuted_r_beta_coef_0 = {}
    permuted_r_beta_coef_1 = {}
    permuted_r_beta_coef_2 = {}
    permuted_r_beta_coef_3 = {}
    permuted_r_beta_coef_4 = {}
    permuted_r_beta_coef_5 = {}
    permuted_r_beta_coef_6 = {}
    permuted_r_beta_coef_7 = {}
    p_val = {}
    
    for node in range(len(roi_list)):
        Y = neural_similarity_ROIS[node]
        Y_label = f'neural_node_{node}'
        SH_roi_data = roi_data_ALL[node]
        
        beta_coef[node], permuted_r_beta_coef_0[node], permuted_r_beta_coef_1[node], permuted_r_beta_coef_2[node], \
        permuted_r_beta_coef_3[node], permuted_r_beta_coef_4[node], permuted_r_beta_coef_5[node], \
        permuted_r_beta_coef_6[node], permuted_r_beta_coef_7[node], p_val[node] = \
            run_permutation_test_3var(node, Y, X1, X2, X3, Y_label, X1_label, X2_label, X3_label, 
                                      N_PERMUTE, SHUFFLE, SH_roi_data, subj_list)
    
    # Save results
    df_rlt = pd.DataFrame()
    for n in range(len(roi_list)): 
        df_rlt.loc[n, 'ROI'] = roi_data_ALL_label[n]
        
        df_rlt.loc[n, 'B_intercept'] = beta_coef[n]['B_intercept']
        df_rlt.loc[n, f'B_{X1_label}'] = beta_coef[n][f'B_{X1_label}']
        df_rlt.loc[n, f'B_{X2_label}'] = beta_coef[n][f'B_{X2_label}']
        df_rlt.loc[n, f'B_{X3_label}'] = beta_coef[n][f'B_{X3_label}']
        df_rlt.loc[n, f'B_{X1_label}*{X2_label}'] = beta_coef[n][f'B_{X1_label}*{X2_label}']
        df_rlt.loc[n, f'B_{X1_label}*{X3_label}'] = beta_coef[n][f'B_{X1_label}*{X3_label}']
        df_rlt.loc[n, f'B_{X2_label}*{X3_label}'] = beta_coef[n][f'B_{X2_label}*{X3_label}']
        df_rlt.loc[n, f'B_{X1_label}*{X2_label}*{X3_label}'] = beta_coef[n][f'B_{X1_label}*{X2_label}*{X3_label}']
        
        df_rlt.loc[n, 'p_intercept'] = p_val[n]['p_intercept']
        df_rlt.loc[n, f'p_{X1_label}'] = p_val[n][f'p_{X1_label}']
        df_rlt.loc[n, f'p_{X2_label}'] = p_val[n][f'p_{X2_label}']
        df_rlt.loc[n, f'p_{X3_label}'] = p_val[n][f'p_{X3_label}']
        df_rlt.loc[n, f'p_{X1_label}*{X2_label}'] = p_val[n][f'p_{X1_label}*{X2_label}']
        df_rlt.loc[n, f'p_{X1_label}*{X3_label}'] = p_val[n][f'p_{X1_label}*{X3_label}']
        df_rlt.loc[n, f'p_{X2_label}*{X3_label}'] = p_val[n][f'p_{X2_label}*{X3_label}']
        df_rlt.loc[n, f'p_{X1_label}*{X2_label}*{X3_label}'] = p_val[n][f'p_{X1_label}*{X2_label}*{X3_label}']
    
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}_{X3_label}_permute{N_PERMUTE}_N{len(subj_list)}.csv'
    savepath = os.path.join(savedir, savename)
    print(f'<df_rlf> saved as {savepath}')
    df_rlt.to_csv(savepath, index=0)
    
    # Save permuted values as json files
    for idx, coef in enumerate([permuted_r_beta_coef_0, permuted_r_beta_coef_1, permuted_r_beta_coef_2, permuted_r_beta_coef_3, 
                                permuted_r_beta_coef_4, permuted_r_beta_coef_5, permuted_r_beta_coef_6, permuted_r_beta_coef_7]):
        savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}_{X3_label}-permutedBeta{idx}_{N_PERMUTE}permuted_N{len(subj_list)}.json'
        savepath = os.path.join(savedir, savename)
        with open(savepath, 'w') as f:
            json.dump(coef, f)












def regression_model_3var_woIT(Y, X1, X2, X3, Y_label, X1_label, X2_label, X3_label): 
    ##### flatten & remove zero from matrices #####

    Y = flatten_upper_triangle(Y)
    X1 = flatten_upper_triangle(X1)
    X2 = flatten_upper_triangle(X2)
    X3 = flatten_upper_triangle(X2)

    ##### Run regression model ##### 
    reg_rlt = {} 

    # Create a design matrix with main effects and interaction term
    design_matrix = np.column_stack((np.ones_like(X1), X1, X2, X3))

    # Create a linear regression model
    model = LinearRegression()

    # Fit the model to the data
    model.fit(design_matrix, Y)

    # save results 
    reg_rlt['B_intercept'] = model.intercept_
    reg_rlt[f'B_{X1_label}'] = model.coef_[1]
    reg_rlt[f'B_{X2_label}'] = model.coef_[2]
    reg_rlt[f'B_{X3_label}'] = model.coef_[3]

    return(reg_rlt)


def run_permutation_test_3var_woIT(node, 
                              Y, X1, X2, X3, Y_label, X1_label, X2_label, X3_label,
                              N_PERMUTE, SHUFFLE, SH_roi_data, subj_list):
    
    print(f'processing node {node}...')
    n_subj = len(subj_list)
    #### run regression model for model1 (Y ~ X1 + X2 + X1 * X2) ####     
    beta_coef = regression_model_3var_woIT(Y, X1, X2, X3, Y_label, X1_label, X2_label, X3_label)
    
    #### Non-parametric permutation testing for the correlation coefficient ####
    node_permuted_beta_coef_0 = []
    node_permuted_beta_coef_1 = []
    node_permuted_beta_coef_2 = []
    node_permuted_beta_coef_3 = []

    for n in tqdm(range(N_PERMUTE)):
        # print(f'  {n+1}/{N_PERMUTE} permuting...')
        if SHUFFLE == 'neural':
            SH_cols = list(SH_roi_data.columns)
            random.shuffle(SH_cols)
            SH_roi_data.columns = SH_cols # re-assign the shuffled subject name 
            
            SH_neural_similarity = np.zeros((n_subj, n_subj))
            for s1, sub1 in enumerate(subj_list): 
                for s2, sub2 in enumerate(subj_list[s1 + 1:], start = s1 + 1): # Start from si to avoid redundant pairs
                    
                    SH_roi_data_filtered = SH_roi_data[[sub1, sub2]].dropna(axis = 0) # Just drop the rows with any nan! 
                    time_series1  = SH_roi_data_filtered[sub1]
                    time_series2  = SH_roi_data_filtered[sub2]

                    # Get corr for shuffled neural similarity matrix
                    corr = correlation(time_series1, time_series2, metric = 'pearson')
                    SH_neural_similarity[s1, s2] = corr
    
            ### get r value with the shuffled data     
            shuffled_Y = SH_neural_similarity
        else: 
             raise ValueError('SHUFFLE should be set to neural. If you want anything else, modify the function!')

        # run regression model with the shuffled Y data 
        permuted_rlt = regression_model_3var_woIT(shuffled_Y, X1, X2, X3, Y_label, X1_label, X2_label, X3_label)
        # save results (each value 1 permutation, total N_PERMUTE values each)
        node_permuted_beta_coef_0.append(permuted_rlt['B_intercept'])
        node_permuted_beta_coef_1.append(permuted_rlt[f'B_{X1_label}'])
        node_permuted_beta_coef_2.append(permuted_rlt[f'B_{X2_label}'])
        node_permuted_beta_coef_3.append(permuted_rlt[f'B_{X3_label}'])
        
    p_val = {'p_intercept': _calc_pvalue(node_permuted_beta_coef_0, beta_coef['B_intercept'], tail = 2),
              f'p_{X1_label}': _calc_pvalue(node_permuted_beta_coef_1, beta_coef[f'B_{X1_label}'], tail = 2),
              f'p_{X2_label}': _calc_pvalue(node_permuted_beta_coef_2, beta_coef[f'B_{X2_label}'], tail = 2),
             f'p_{X3_label}': _calc_pvalue(node_permuted_beta_coef_3, beta_coef[f'B_{X3_label}'], tail=2)}
    
    return (beta_coef, node_permuted_beta_coef_0, node_permuted_beta_coef_1, node_permuted_beta_coef_2, node_permuted_beta_coef_3, p_val)
    
def run_regression_model_3var_woIT(X1, X2, X3, Y, X1_label, X2_label, X3_label, Y_label, 
                                   ROI, N_PERMUTE, label, 
                                   neural_similarity_ROIS, roi_data_ALL, roi_data_ALL_label,
                                   subj_list, savedir, roi_list, SHUFFLE=SHUFFLE):
    
## Run regression model with permutation testing
    # Initialize dictionaries to store results
    beta_coef = {}#manager.dict()
    permuted_r_beta_coef_0 = {}#manager.dict()
    permuted_r_beta_coef_1 = {}#manager.dict()
    permuted_r_beta_coef_2 = {}#manager.dict()
    permuted_r_beta_coef_3 = {}

    p_val = {} #manager.dict()
    
    for node in range(len(roi_list)):
        Y = neural_similarity_ROIS[node]
        Y_label = f'neural_node_{node}'
        SH_roi_data = roi_data_ALL[node]
        
        beta_coef[node], permuted_r_beta_coef_0[node], permuted_r_beta_coef_1[node], permuted_r_beta_coef_2[node], permuted_r_beta_coef_3[node], p_val[node] = run_permutation_test_3var_woIT(node, Y, X1, X2, X3, Y_label, X1_label, X2_label, X3_label, N_PERMUTE, SHUFFLE, SH_roi_data, subj_list)
                
    # Save results
    df_rlt = pd.DataFrame()
    for n in range(len(roi_list)): 
        df_rlt.loc[n, 'ROI'] = roi_data_ALL_label[n]
        
        df_rlt.loc[n, 'B_intercept'] = beta_coef[n]['B_intercept']
        df_rlt.loc[n, f'B_{X1_label}'] = beta_coef[n][f'B_{X1_label}']
        df_rlt.loc[n, f'B_{X2_label}'] = beta_coef[n][f'B_{X2_label}']
        df_rlt.loc[n, f'B_{X3_label}'] = beta_coef[n][f'B_{X3_label}']
        
        df_rlt.loc[n, 'p_intercept'] = p_val[n]['p_intercept']
        df_rlt.loc[n, f'p_{X1_label}'] = p_val[n][f'p_{X1_label}']
        df_rlt.loc[n, f'p_{X2_label}'] = p_val[n][f'p_{X2_label}']
        df_rlt.loc[n, f'p_{X3_label}'] = p_val[n][f'p_{X3_label}']


    
    savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}_{X3_label}_permute{N_PERMUTE}_N{len(subj_list)}_woIT.csv'
    savepath = os.path.join(savedir, savename)
    print(f'<df_rlf> saved as {savepath}')
    df_rlt.to_csv(savepath, index= 0)


    for idx, coef in enumerate([permuted_r_beta_coef_0, permuted_r_beta_coef_1, permuted_r_beta_coef_2, permuted_r_beta_coef_3]):
        savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}_{X3_label}-permutedBeta{idx}_{N_PERMUTE}permuted_N{len(subj_list)}_woIT.json'
        savepath = os.path.join(savedir, savename)
        with open(savepath, 'w') as f:
            json.dump(coef, f)



    
    # # Save permuted values as json file 
    # savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}-permutedBeta0_{N_PERMUTE}permuted_N{len(subj_list)}_woIT.json'
    # savepath = os.path.join(savedir, savename)
    # with open(savepath, 'w') as f:
    #     json.dump(permuted_r_beta_coef_0, f)
        
    # savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}-permutedBeta1_{N_PERMUTE}permuted_N{len(subj_list)}_woIT.json'
    # savepath = os.path.join(savedir, savename)
    # with open(savepath, 'w') as f:
    #     json.dump(permuted_r_beta_coef_1, f)
        
    # savename = f'{label}_{ROI}_ISRSA-regression_{X1_label}_{X2_label}-permutedBeta2_{N_PERMUTE}permuted_N{len(subj_list)}_woIT.json'
    # savepath = os.path.join(savedir, savename)
    # with open(savepath, 'w') as f:
    #     json.dump(permuted_r_beta_coef_2, f)