#!/bin/bash

# Create new tmux session
tmux new-session -s ISRSA_reg_1 -d

# Split windows into 4 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split into 0 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3


# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python ro_5_0_8_ISRSA_regression_DSMnn_self.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python ro_5_0_9_ISRSA_regression_DSMnn_emb.py" C-m
tmux send-keys -t $SESSION_NAME:0.2 "conda activate dtx_movie && python ro_5_0_91_ISRSA_regression_DSMnn_DSMannak.py" C-m
tmux send-keys -t $SESSION_NAME:0.3 "conda activate dtx_movie && python ro_5_0_92_ISRSA_regression_DSMnn_self_label.py" C-m




# Create new tmux session
tmux new-session -s ISRSA_reg_2 -d

# Split windows into 4 panes
tmux split-window -h   # Split into 0 and 1
tmux split-window -v   # Split 1 into 1 and 2
tmux select-pane -t 0
tmux split-window -v   # Split 0 into 0 and 3

# Balance the panes
tmux select-layout tiled

tmux send-keys -t $SESSION_NAME:0.0 "conda activate dtx_movie && python ro_5_0_93_ISRSA_regression_DSMnn_embQUIT.py" C-m
tmux send-keys -t $SESSION_NAME:0.1 "conda activate dtx_movie && python ro_5_0_94_ISRSA_regression_DSMnn_embCONTROL.py" C-m
