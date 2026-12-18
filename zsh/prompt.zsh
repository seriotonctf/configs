# Load this once from an interactive Zsh session.
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git fzf zsh-completions zsh-autosuggestions zsh-syntax-highlighting)
fpath+=("$ZSH/custom/plugins/zsh-completions/src")
source "$ZSH/oh-my-zsh.sh"
source "$HOME/.config/rice/command-text.zsh"
source "$HOME/.config/rice/p10k.zsh"
