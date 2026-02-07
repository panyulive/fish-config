#!/bin/bash
# 複数の引数（選択されたセッション）を処理
for arg in "$@"; do
    session=$(echo "$arg" | awk '{print $1}')
    if [ "$session" != "[NEW]" ]; then
        tmux kill-session -t "$session" 2>/dev/null
    fi
done
