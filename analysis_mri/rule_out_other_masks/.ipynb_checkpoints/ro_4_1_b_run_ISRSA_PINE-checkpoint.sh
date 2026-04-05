#!/bin/bash

# Create new tmux session
tmux new-session -s b_ISRSA_PINE_1 -d

# Split windows into 4 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split into 0 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3


# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python ro_4_1_b_0_ISRSA_craving_corr_PINE.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python ro_4_1_b_2_ISRSA_self_corr_PINE.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python ro_4_1_b_6_ISRSA_dsm_NN_PINE.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python ro_4_1_b_7_ISRSA_dsm_ANNAK_PINE.py" C-m




# Create new tmux session
tmux new-session -s b_ISRSA_PINE_2 -d

# Split windows into 4 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split 1 into 1 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3
tmux select-pane -t 2
tmux split-window -h   # Split 2 into 2 and 4

# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python ro_4_1_b_8_ISRSA_dsm_jaccard_PINE.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python ro_4_1_b_9_ISRSA_speech_emb_model_cosine_PINE.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python ro_4_1_b_91_ISRSA_speech_emb_quit_cosine_PINE.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python ro_4_1_b_90_ISRSA_speech_label_jaccard_PINE.py" C-m
tmux send-keys -t $SESSION_NAME:0.4 "conda activate dtx_movie && python ro_4_1_b_92_ISRSA_speech_emb_control_cosine_PINE.py" C-m
