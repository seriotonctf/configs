# Bright input, with suggestions and invalid commands styled separately.
if (( ${+ZSH_HIGHLIGHT_STYLES} )); then
  ZSH_HIGHLIGHT_STYLES[arg0]='fg=green'
  ZSH_HIGHLIGHT_STYLES[precommand]='fg=green'
  ZSH_HIGHLIGHT_STYLES[default]='fg=15'
  ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=15'
  ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=15'
  ZSH_HIGHLIGHT_STYLES[path]='fg=15,underline'
  ZSH_HIGHLIGHT_STYLES[autodirectory]='fg=15,underline'
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=yellow'
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=yellow'
  ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=yellow'
  ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=yellow'
  ZSH_HIGHLIGHT_STYLES[globbing]='fg=15'
fi
