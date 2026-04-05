#!/bin/bash

# Create new tmux session
tmux new-session -s a_ISRSA_BRS_1 -d

# Split windows into 4 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split into 0 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3


# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python ro_4_1_a_0_ISRSA_craving_corr_BRS.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python ro_4_1_a_2_ISRSA_self_corr_BRS.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python ro_4_1_a_6_ISRSA_dsm_NN_BRS.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python ro_4_1_a_7_ISRSA_dsm_ANNAK_BRS.py" C-m




# Create new tmux session
tmux new-session -s a_ISRSA_BRS_2 -d

# Split windows into 4 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split into 0 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3


# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python ro_4_1_a_8_ISRSA_dsm_jaccard_BRS.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python ro_4_1_a_9_ISRSA_speech_emb_model_cosine_BRS.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python ro_4_1_a_90_ISRSA_speech_label_jaccard_BRS.py" C-m
