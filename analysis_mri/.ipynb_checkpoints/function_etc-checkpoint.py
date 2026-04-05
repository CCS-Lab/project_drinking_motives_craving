import os
import nibabel as nib
import numpy as np

def get_nonzero_index(MASK): 
    MASK_array = np.array(MASK)  # Convert memmap to NumPy array

    # Get indices of non-zero values
    non_zero_indices = np.nonzero(MASK_array)
#     non_zero_indices_df = pd.DataFrame({'x_index': non_zero_indices[0], 
#                                         'y_index': non_zero_indices[1],
#                                         'z_index': non_zero_indices[2]
#                                        })
    
    non_zero_tuples = list(zip(non_zero_indices[0], non_zero_indices[1], non_zero_indices[2]))

    return(non_zero_tuples)


def save_csv_to_nifti(rlt, COL, mask_dir, mask_list, SAVEPATH): 
# rlt: [pd.DataFrame] that contains results 
# COL: [str] column name that contains value you want to save to the brain mask
# mask_dir: [str] path of the directory that contains mask 
# mask_list: [list] that contains directory name under mask_dir
# SAVENAME: [str] name to save the file 

    # save values of COL to dictionary 
    r_dict = dict()
    for mi, mask_file in enumerate(mask_list):
        mask_list.sort()    
        mask_path = os.path.join(mask_dir, mask_list[mi])
        mask_info = mask_file.split('.')[0] 
        mask_col = mask_info

        # Load the mask image
        mask_img = nib.load(mask_path)
        mask_data = mask_img.get_fdata()

        # Fill the ISC_mean value to the mask 
        mask_r = mask_data.copy()
        mask_r[mask_r != 0] = rlt.loc[mask_col, COL]

        # Save to dict
        r_dict[mask_col] = mask_r
        
    # Create empty data - set all values in the copy to zero
    r_atlas = mask_r.copy()
    r_atlas[:] = 0
    get_nonzero_index(r_atlas)
    key_list = list(r_dict.keys())

    # collapse all mask_data into a single file => save as nii file! 
    print('------------------------------------------------')
    for mi in key_list:  
        org_len = len(get_nonzero_index(r_atlas))
        r_atlas = r_atlas + r_dict[mi]
        if org_len + len(get_nonzero_index(r_dict[mi])) == len(get_nonzero_index(r_atlas)):
            print(mi, ':', org_len, '+', len(get_nonzero_index(r_dict[mi])), '=>', len(get_nonzero_index(r_atlas)))
        else: 
            print(mi, ':', org_len, '+', len(get_nonzero_index(r_dict[mi])), '=>', len(get_nonzero_index(r_atlas)), '*')
    print('------------------------------------------------')

    # check values 
    total = len(get_nonzero_index(r_atlas))
    plus = len(r_atlas[(r_atlas < 1) & (r_atlas > 0)])
    minus = len(r_atlas[r_atlas < 0])

    if total == plus + minus: 
        print(f'- voxels with values: {total}')
    else: 
        print('ERROR: number of voxels does not match!!')
      
    # Save the NIfTI image to a file
    template_mask = nib.load(mask_path)# Load the template mask to get header information   
    nii_img = nib.Nifti1Image(r_atlas, affine=template_mask.affine, header=template_mask.header) # Create a new NIfTI image using the template mask header and the ISC_atlas data
    nib.save(nii_img, SAVEPATH)
    print(f'- nifti image saved as {SAVEPATH}')
    
    return(nii_img)