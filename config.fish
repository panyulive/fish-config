# Homebrew on Apple Silicon
if test -d /opt/homebrew/bin
  set -gx PATH /opt/homebrew/bin $PATH
end

# WSL環境でブラウザをWindowsに転送（tmux内でも動作）
if test -f /proc/sys/fs/binfmt_misc/WSLInterop
    set -gx BROWSER ~/.local/bin/wsl-open
end

if status is-interactive
    # Commands to run in interactive sessions can go here

    # SSH鍵の自動追加（Agentが起動していて、鍵が未登録の場合）
    if test -S "$SSH_AUTH_SOCK"; and not ssh-add -l >/dev/null 2>&1
        ssh-add ~/.ssh/id_ed25519 2>/dev/null
    end

    # tmux 自動起動（WSL起動時）
    # サブターミナルでは NO_TMUX=1 fish で起動するとスキップ
    if not set -q TMUX; and not set -q NO_TMUX; and command -q tmux
        # 次のセッション番号を生成する関数
        function __tmux_next_session_number
            set -l max 0
            for session in (tmux list-sessions -F "#{session_name}" 2>/dev/null)
                if string match -qr '^session-([0-9]+)$' $session
                    set -l num (string replace -r '^session-([0-9]+)$' '$1' $session)
                    if test $num -gt $max
                        set max $num
                    end
                end
            end
            echo (math $max + 1)
        end

        # 既存のtmuxセッションを取得
        set -l sessions (tmux list-sessions -F "#{session_name}" 2>/dev/null)

        if test (count $sessions) -gt 0
            if command -q fzf
                # fzfを使ったプレビュー付き選択
                set -l preview_script ~/.config/fish/functions/tmux_preview.sh
                set -l kill_script ~/.config/fish/functions/tmux_kill.sh
                set -l list_cmd 'echo "[NEW] 新規セッションを作成"; tmux list-sessions -F "#{session_name} (#{session_windows} windows, #{?session_attached,attached,detached})" 2>/dev/null'

                # セッション一覧 + 新規作成オプション
                set -l selection (begin
                    echo "[NEW] 新規セッションを作成"
                    tmux list-sessions -F "#{session_name} (#{session_windows} windows, #{?session_attached,attached,detached})"
                end | fzf --height=50% --reverse --multi \
                    --header="↑↓:移動 / d:マーク / u:解除 / x:削除実行 / Enter:決定" \
                    --marker="✗" \
                    --preview="$preview_script {}" \
                    --preview-window=right:60%:wrap \
                    --bind="d:toggle" \
                    --bind="u:deselect" \
                    --bind="x:execute-silent($kill_script {+})+reload($list_cmd)+clear-selection")

                if test -n "$selection"
                    set -l selected_session (echo $selection | awk '{print $1}')

                    if test "$selected_session" = "[NEW]"
                        set -l new_num (__tmux_next_session_number)
                        tmux new -s "session-$new_num"
                    else
                        tmux attach -t $selected_session
                    end
                else
                    # Escでキャンセルした場合はtmuxなしで起動
                    echo "tmuxなしで起動します"
                end
            else
                # fzfがない場合のフォールバック
                echo "tmux セッションが見つかりました:"
                echo ""
                echo "  [n] 新規セッションを作成"
                set -l i 1
                for session in $sessions
                    echo "  [$i] $session にアタッチ"
                    set i (math $i + 1)
                end
                echo ""

                read -P "選択してください [n/1-"(count $sessions)"]: " choice

                switch $choice
                    case n N
                        set -l new_num (__tmux_next_session_number)
                        tmux new -s "session-$new_num"
                    case ''
                        tmux attach -t $sessions[1]
                    case '*'
                        if string match -qr '^[0-9]+$' $choice
                            if test $choice -ge 1 -a $choice -le (count $sessions)
                                tmux attach -t $sessions[$choice]
                            else
                                echo "無効な選択です。新規セッションを作成します。"
                                set -l new_num (__tmux_next_session_number)
                                tmux new -s "session-$new_num"
                            end
                        else
                            echo "無効な選択です。新規セッションを作成します。"
                            set -l new_num (__tmux_next_session_number)
                            tmux new -s "session-$new_num"
                        end
                end
            end
        else
            # セッションがない場合は新規作成
            tmux new -s session-1
        end

        functions -e __tmux_next_session_number
    end
end


# rbenv の初期化
set -x PATH $HOME/.rbenv/bin $PATH
status --is-interactive; and source (rbenv init -|psub)

set -U fish_user_paths $HOME/.local/bin $fish_user_paths


# The next line updates PATH for the Google Cloud SDK.
if [ -f '/home/yuki/tmp/google-cloud-sdk/path.fish.inc' ]; . '/home/yuki/tmp/google-cloud-sdk/path.fish.inc'; end
