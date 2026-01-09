# Homebrew on Apple Silicon
if test -d /opt/homebrew/bin
  set -gx PATH /opt/homebrew/bin $PATH
end

if status is-interactive
    # Commands to run in interactive sessions can go here
end


# rbenv の初期化
set -x PATH $HOME/.rbenv/bin $PATH
status --is-interactive; and source (rbenv init -|psub)

set -U fish_user_paths $HOME/.local/bin $fish_user_paths


