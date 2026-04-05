#!/bin/bash

# Create new tmux session
tmux new-session -s a_43_ISRSA_partial_matched_1 -d

# Split windows into 6 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split 1 into 1 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3
# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python a_43_1_0_ISRSA_craving_corr_Shen_partial_matched.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python a_43_1_2_ISRSA_self_corr_Shen_partial_matched.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python a_43_1_6_ISRSA_dsm_NN_Shen_partial_matched.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python a_43_1_7_ISRSA_dsm_ANNAK_Shen_partial_matched.py" C-m



# Create new tmux session
tmux new-session -s a_43_ISRSA_partial_matched_2 -d

# Split windows into 6 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split 1 into 1 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3

# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python a_43_1_8_ISRSA_dsm_jaccard_Shen_partial_matched.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python a_43_1_9_ISRSA_speech_emb_model_cosine_Shen_partial_matched.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python a_43_1_90_ISRSA_speech_label_jaccard_Shen_partial_matched.py" C-m
