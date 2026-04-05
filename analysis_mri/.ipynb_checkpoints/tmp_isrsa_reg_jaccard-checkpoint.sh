#!/bin/bash

# Create new tmux session
tmux new-session -s ISRSA_jaccard_1 -d

# Split windows into 6 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split 1 into 1 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3
tmux select-pane -t 2
tmux split-window -h   # Split 2 into 2 and 4

# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python a_43_1_8_ISRSA_dsm_jaccard_Shen_partial_matched.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python c_5_0_10_ISRSA_regression_NCS.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python c_42_1_8_ISRSA_dsm_jaccard_NCS_partial.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python c_5_0_9_ISRSA_regression_NCS.py" C-m


# Create new tmux session
tmux new-session -s ISRSA_jaccard_2 -d

# Split windows into 6 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split 1 into 1 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3
tmux select-pane -t 2
tmux split-window -h   # Split 2 into 2 and 4

# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python c_43_1_8_ISRSA_dsm_jaccard_NCS_partial_matched.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python c_5_0_10_ISRSA_regression_NCS.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python a_4_1_8_ISRSA_dsm_jaccard_Shen.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python a_42_1_8_ISRSA_dsm_jaccard_Shen_partial.py" C-m
