#!/bin/bash

# Create new tmux session
tmux new-session -s c_ISRSA_0to3_partial -d

# Split windows into 6 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split 1 into 1 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3
tmux select-pane -t 2
tmux split-window -h   # Split 2 into 2 and 4
tmux select-pane -t 3
tmux split-window -h   # Split 3 into 3 and 5


# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python c_42_1_0_ISRSA_craving_corr_NCS_partial.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python c_42_1_1_ISRSA_craving_dist_NCS_partial.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python c_42_1_2_ISRSA_self_corr_NCS_partial.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python c_42_1_3_ISRSA_self_dist_NCS_partial.py" C-m
tmux send-keys -t $SESSION_NAME:0.4 "conda activate dtx_movie && python c_42_1_90_ISRSA_speech_label_jaccard_NCS_partial.py" C-m




# Create new tmux session
tmux new-session -s c_ISRSA_4to9_partial -d

# Split windows into 6 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split 1 into 1 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3
tmux select-pane -t 2
tmux split-window -h   # Split 2 into 2 and 4
tmux select-pane -t 3
tmux split-window -h   # Split 3 into 3 and 5

# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python c_42_1_4_ISRSA_pca_NN_NCS_partial.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python c_42_1_5_ISRSA_pca_ANNAK_NCS_partial.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python c_42_1_6_ISRSA_dsm_NN_NCS_partial.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python c_42_1_7_ISRSA_dsm_ANNAK_NCS_partial.py" C-m
tmux send-keys -t $SESSION_NAME:0.4 "conda activate dtx_movie && python c_42_1_8_ISRSA_dsm_jaccard_NCS_partial.py" C-m
tmux send-keys -t $SESSION_NAME:0.5 "conda activate dtx_movie && python c_42_1_9_ISRSA_speech_cosine_NCS_partial.py" C-m
