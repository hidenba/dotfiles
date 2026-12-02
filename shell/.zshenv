# 1Password SSH agent
# SSHで入ってエージェント転送(ssh -A)されているときは、転送されてきた手元のエージェントを使う。
# (1Passwordの承認ダイアログはこのPCの画面に出るため、リモートからは承認できない)
if [ -z "$SSH_CONNECTION" ] || [ -z "$SSH_AUTH_SOCK" ]; then
  export SSH_AUTH_SOCK="$HOME/.1password/agent.sock"
fi
export GOENV_ROOT="$HOME/.goenv"
export GOBIN="$GOPATH/bin"
export PATH="$GOBIN:$GOENV_ROOT/bin:$PATH"

# シークレット類はGit管理外の ~/.zshenv.local に置く
[ -f ~/.zshenv.local ] && source ~/.zshenv.local
