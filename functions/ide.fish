function ide --description "Emacs + Claude Code をtmuxで起動"
    if not set -q TMUX
        # tmux外から実行: 新しいセッションを作成
        tmux new-session -d -s ide -c (pwd)
        tmux send-keys -t ide 'emacs .' Enter
        tmux split-window -t ide -h -p 40 -c (pwd)
        tmux send-keys -t ide 'claude' Enter
        tmux select-pane -t ide -L
        tmux attach -t ide
    else
        # tmux内から実行: 新しいウィンドウを作成
        tmux new-window -c (pwd)
        tmux send-keys 'emacs .' Enter
        tmux split-window -h -p 40 -c (pwd)
        tmux send-keys 'claude' Enter
        tmux select-pane -L
    end
end
