#!/bin/bash
session=$(echo "$1" | awk '{print $1}')
if [ "$session" = "[NEW]" ]; then
    echo "新規セッションを作成します"
else
    # -S -で履歴全体、-eでエスケープシーケンス保持、tailで最後の部分を表示
    tmux capture-pane -t "$session" -p -S - 2>/dev/null | tail -n 50 || echo "プレビュー不可"
fi
