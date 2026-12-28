# マシン名の代わりにディレクトリ名を表示
export PS1="%~ %n "

# 日本語を使用
export LANG=ja_JP.UTF-8

# パスを追加したい場合
export PATH=$HOME/bin:$PATH
export PATH=$HOME/.nodebrew/current/bin:$PATH
export PATH="/opt/homebrew/opt/node/bin:$PATH"

# 色を使用
autoload -Uz colors
colors

# プロンプトの色
# Prompt color
# PROMPT='%F{cyan}%~%f %F{yellow}%n%f %# '
PROMPT='%B%F{green}%~%f%b %F{blue}%n%f %F{magenta}❯%f '

# --- 補完設定 ---
autoload -Uz compinit
compinit

# 矢印キーで補完候補を選ぶためのモジュール
zmodload -i zsh/complist

# 2件以上候補があるとき、選択メニューに入る
zstyle ':completion:*' menu yes=2 select=2

# 補完候補に色をつける
if [[ -n "${LS_COLORS:-}" ]]; then
  zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
fi

# 小文字入力でも大文字候補を拾う
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'


# Shift-Tab で前の候補へ戻る。macOS Terminal ならだいたいこれ
bindkey '^[[Z' reverse-menu-complete


# --- zsh autosuggestions ---

source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Tab: 灰色の suggestion があれば確定、なければ通常補完
# 灰色の候補がコマンド名だけなら確定し、それ以外は通常補完
_tab_accept_or_complete() {
    setopt localoptions extendedglob
    local candidate="$BUFFER$POSTDISPLAY"

    if [[ -n $POSTDISPLAY && -z $RBUFFER &&
          ( $candidate == [[:alnum:]_.-]## ||
            $candidate == 'ssh '[[:alnum:]_][[:alnum:]_.@-]# ) ]]; then
        zle autosuggest-accept
    else
        zle expand-or-complete
    fi
}
zle -N _tab_accept_or_complete
bindkey '^I' _tab_accept_or_complete
bindkey -M menuselect '^I' accept-line

# 灰色の autosuggestion は Ctrl-Space で確定
bindkey '^ ' autosuggest-accept


# --- syntax highlighting ---
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh



# 他のターミナルとヒストリーを共有
setopt share_history
# ヒストリーに重複を表示しない
setopt histignorealldups
HISTFILE=~/.zsh_history
HISTSIZE=10001
SAVEHIST=10000

# ↑ キー（または Ctrl + P）で、複数行コマンドを無視して1つ前の履歴へ
bindkey "^[[A" up-history
bindkey "^P" up-history

# ↓ キー（または Ctrl + N）で、複数行コマンドを無視して1つ次の履歴へ
bindkey "^[[B" down-history
bindkey "^N" down-history


# エイリアス
alias lst='ls -ltr --color=auto'
alias l='ls -ltr --color=auto'
alias la='ls -la --color=auto'
alias ll='ls -l --color=auto'
alias v='vim'
alias vi='vim'

# historyに日付を表示
alias h='fc -lt '%F %T' 1'
alias cp='cp -i'
alias rm='rm -i'
alias mkdir='mkdir -p'
alias ..='c ../'
alias back='pushd'
alias diff='diff -U1'

export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"

  if type brew &>/dev/null; then
    FPATH=$(brew --prefix)/share/zsh-completions:$FPATH

    autoload -Uz compinit
    compinit
  fi

. "$HOME/.local/bin/env"
export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"

autoload -U +X bashcompinit && bashcompinit
complete -o nospace -C /opt/homebrew/bin/terraform terraform

# codex aws profile
alias aws-llm-login='AWS_CONFIG_FILE="$HOME/.aws/config" AWS_PROFILE=zen-readonly aws sso login --profile zen-readonly'
# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/hiroki/.docker/completions $fpath)
autoload -Uz compinit
(( ${+_comps[docker]} )) || compinit
# End of Docker CLI completions

# AWS profile switch shortcut
awsadmin() {
  export AWS_PROFILE=zen-iam-admin

  # まず現在の認証で接続を試す
  if aws sts get-caller-identity; then
    return 0
  fi

  # 認証失敗時はSSOログイン
  echo "AWS認証を確認できません。SSOログインを開始します..."

  if aws sso login --profile "$AWS_PROFILE"; then
    aws sts get-caller-identity
  else
    echo "SSOログインに失敗しました"
    return 1
  fi
}


awsread() {
  export AWS_PROFILE=zen-readonly

  # まず現在の認証で接続を試す
  if aws sts get-caller-identity; then
    return 0
  fi

  # 認証失敗時はSSOログイン
  echo "AWS認証を確認できません。SSOログインを開始します..."

  if aws sso login --profile "$AWS_PROFILE"; then
    aws sts get-caller-identity
  else
    echo "SSOログインに失敗しました"
    return 1
  fi
}

setopt PROMPT_SUBST
PROMPT='%n@%m ${AWS_PROFILE:+[AWS:$AWS_PROFILE]} %~ %# '
