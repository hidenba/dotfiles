# 1Password SSH agent
# SSHで入ってエージェント転送(ssh -A)されているときは、転送されてきた手元のエージェントを使う。
# (1Passwordの承認ダイアログはこのPCの画面に出るため、リモートからは承認できない)
if [ -z "$SSH_CONNECTION" ] || [ -z "$SSH_AUTH_SOCK" ]; then
  export SSH_AUTH_SOCK="$HOME/.1password/agent.sock"
fi

# herdr のペインは SSH_CONNECTION を持たないので上の判定では 1Password になってしまう。
# SSH で入っていて転送エージェント(~/.ssh/agent/s.*sshd*)が生きていればそちらを使い、
# ~/.ssh/config の Match で 1Password に切り替わらないよう SSH_CONNECTION も立てる。
_use_forwarded_agent() {
  [ -n "$HERDR_ENV" ] || return
  # 今のソケットが転送エージェントで、まだ存在していれば何もしない
  case "$SSH_AUTH_SOCK" in *sshd*) [ -S "$SSH_AUTH_SOCK" ] && return ;; esac
  local s
  for s in $(ls -t "$HOME"/.ssh/agent/s.*sshd* 2>/dev/null); do
    [ -S "$s" ] || continue
    SSH_AUTH_SOCK="$s" ssh-add -l >/dev/null 2>&1
    [ $? -le 1 ] || continue   # 2 = 接続できない(切断済み)
    export SSH_AUTH_SOCK="$s"
    export SSH_CONNECTION="${SSH_CONNECTION:-herdr-forwarded-agent}"
    return
  done
  # 転送エージェントが無ければ(PCの前にいるとき) 1Password に戻す
  if [ "$SSH_CONNECTION" = "herdr-forwarded-agent" ]; then
    unset SSH_CONNECTION
    export SSH_AUTH_SOCK="$HOME/.1password/agent.sock"
  fi
}
_use_forwarded_agent
# SSH を繋ぎ直すとソケットが変わるので、プロンプトごとに追従する
if [[ -o interactive ]] && [ -n "$HERDR_ENV" ]; then
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _use_forwarded_agent
fi
export GOENV_ROOT="$HOME/.goenv"
export GOBIN="$GOPATH/bin"
export PATH="$GOBIN:$GOENV_ROOT/bin:$PATH"

# シークレット類はGit管理外の ~/.zshenv.local に置く
[ -f ~/.zshenv.local ] && source ~/.zshenv.local
