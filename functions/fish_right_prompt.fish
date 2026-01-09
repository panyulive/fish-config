function fish_right_prompt
    # Git が存在かつリポジトリ内なら右端にブランチ表示
    if type -q git; and git rev-parse --is-inside-work-tree >/dev/null 2>&1
        set_color magenta
        echo -n (git rev-parse --abbrev-ref HEAD)
        set_color normal
    end
end
