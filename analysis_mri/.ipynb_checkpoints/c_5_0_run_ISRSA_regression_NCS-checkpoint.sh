#!/bin/bash

# Create new tmux session
tmux new-session -s c_ISRSA_regression_0to3 -d

# Split windows into 4 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split into 0 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3


# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python c_5_0_0_ISRSA_regression_NCS.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python c_5_0_1_ISRSA_regression_NCS.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python c_5_0_2_ISRSA_regression_NCS.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python c_5_0_3_ISRSA_regression_NCS.py" C-m




# Create new tmux session
tmux new-session -s c_ISRSA_regression_4to6 -d

# Split windows into 4 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split into 0 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3


# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python c_5_0_4_ISRSA_regression_NCS.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python c_5_0_5_ISRSA_regression_NCS.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python c_5_0_6_ISRSA_regression_NCS.py" C-m

