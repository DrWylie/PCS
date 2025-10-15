#!/data/data/com.termux/files/usr/bin/bash
# PCS Console Dashboard in Termux using tmux

SESSION="pcs_dashboard"

# Kill any old session
tmux kill-session -t $SESSION 2>/dev/null

# Start new session
tmux new-session -d -s $SESSION

# Split into 5 vertical panes
tmux split-window -h -t $SESSION
tmux split-window -h -t $SESSION
tmux split-window -h -t $SESSION
tmux split-window -h -t $SESSION

# Balance layout
tmux select-layout -t $SESSION even-horizontal

# Pane 0: Activating processes log
tmux send-keys -t $SESSION:0.0 "tail -f ~/PCS/logs/activating.log" C-m

# Pane 1: AI face placeholder
tmux send-keys -t $SESSION:0.1 "cmatrix -b" C-m

# Pane 2: Code editor
tmux send-keys -t $SESSION:0.2 "nano ~/PCS/scripts/work.sh" C-m

# Pane 3: Conversation log
tmux send-keys -t $SESSION:0.3 "tail -f ~/PCS/logs/chat.log" C-m

# Pane 4: System status
tmux send-keys -t $SESSION:0.4 "htop" C-m

# Attach
tmux attach-session -t $SESSION
