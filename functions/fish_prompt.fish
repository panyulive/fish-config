function fish_prompt
    # 左プロンプト：ユーザ名@ホスト名（色付き）とカレントディレクトリ
    set_color green;  echo -n (whoami)"@"
    set_color yellow; echo -n (hostname)" "
    set_color green;  echo -n (prompt_pwd)
    set_color normal

    # 改行して2行目へ
    echo

    # 2行目左端にプロンプト文字
    echo -n '$ > '
end

