# Cove · single-line Powerlevel10k prompt. A dot marks local changes.

'builtin' 'local' '-a' 'p10k_config_opts'
[[ ! -o 'aliases'         ]] || p10k_config_opts+=('aliases')
[[ ! -o 'sh_glob'         ]] || p10k_config_opts+=('sh_glob')
[[ ! -o 'no_brace_expand' ]] || p10k_config_opts+=('no_brace_expand')
'builtin' 'setopt' 'no_aliases' 'no_sh_glob' 'brace_expand'

() {
  emulate -L zsh -o extended_glob
  unset -m '(POWERLEVEL9K_*|DEFAULT_USER)~POWERLEVEL9K_GITSTATUS_DIR'
  [[ $ZSH_VERSION == (5.<1->*|<6->.*) ]] || return

  local muted=8 subtle=7 bright=15 accent=6 red=1 green=2

  typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
    context dir vcs prompt_char
  )
  typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
    background_jobs virtualenv
  )

  # Separate segments with a single space.
  typeset -g POWERLEVEL9K_BACKGROUND=
  typeset -g POWERLEVEL9K_{LEFT,RIGHT}_{LEFT,RIGHT}_WHITESPACE=
  typeset -g POWERLEVEL9K_{LEFT,RIGHT}_SUBSEGMENT_SEPARATOR=' '
  typeset -g POWERLEVEL9K_{LEFT,RIGHT}_SEGMENT_SEPARATOR=
  typeset -g POWERLEVEL9K_VISUAL_IDENTIFIER_EXPANSION=
  typeset -g POWERLEVEL9K_PROMPT_ADD_NEWLINE=false

  # Reserve a space after the Iosevka Nerd Font branch glyph.
  typeset -g POWERLEVEL9K_MODE=nerdfont-v3
  typeset -g POWERLEVEL9K_ICON_PADDING=none
  typeset -g POWERLEVEL9K_ICON_BEFORE_CONTENT=true

  # Prompt symbol: accent, red after a failed command.
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_{VIINS,VICMD,VIVIS}_FOREGROUND=$accent
  typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_{VIINS,VICMD,VIVIS}_FOREGROUND=$red
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIINS_CONTENT_EXPANSION='❯'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VICMD_CONTENT_EXPANSION='❮'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VIVIS_CONTENT_EXPANSION='❮'
  typeset -g POWERLEVEL9K_PROMPT_CHAR_OVERWRITE_STATE=false

  # Keep the last two path components bright.
  typeset -g POWERLEVEL9K_DIR_FOREGROUND=$bright
  typeset -g POWERLEVEL9K_DIR_SHORTENED_FOREGROUND=$muted
  typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND=$bright
  typeset -g POWERLEVEL9K_DIR_ANCHOR_BOLD=true
  typeset -g POWERLEVEL9K_SHORTEN_STRATEGY=truncate_to_last
  typeset -g POWERLEVEL9K_SHORTEN_DELIMITER='…'
  typeset -g POWERLEVEL9K_SHORTEN_DIR_LENGTH=2
  typeset -g POWERLEVEL9K_DIR_MAX_LENGTH=32%
  typeset -g POWERLEVEL9K_SHORTEN_FOLDER_MARKER='.git'
  typeset -g POWERLEVEL9K_DIR_PATH_SEPARATOR='%8F/%15F'
  typeset -g POWERLEVEL9K_DIR_SHOW_WRITABLE=v3
  typeset -g POWERLEVEL9K_DIR_NOT_WRITABLE_FOREGROUND=$subtle
  typeset -g POWERLEVEL9K_DIR_NOT_WRITABLE_ANCHOR_FOREGROUND=$red

  # Format the asynchronous gitstatus result with Zsh builtins only.
  typeset -g POWERLEVEL9K_VCS_MAX_SYNC_LATENCY_SECONDS=0
  typeset -g POWERLEVEL9K_VCS_LOADING_TEXT=
  typeset -g POWERLEVEL9K_VCS_DISABLE_GITSTATUS_FORMATTING=true
  function cove_git() {
    emulate -L zsh
    if [[ -n $P9K_CONTENT ]]; then
      typeset -g cove_status=$P9K_CONTENT
      return
    fi
    local ref=${(V)VCS_STATUS_LOCAL_BRANCH} mark=$'\uF126 '
    if [[ -z $ref ]]; then
      ref=${(V)VCS_STATUS_TAG}
      mark='#'
      if [[ -z $ref ]]; then
        ref=${VCS_STATUS_COMMIT[1,8]}
        mark='@'
      fi
    fi
    # Powerlevel10k temporarily sets COLUMNS to 1024 while measuring segments.
    local -i limit=18 width=${_p9k__clm:-$COLUMNS}
    (( width < 80 )) && limit=12
    (( width < 52 )) && limit=8
    (( $#ref > limit )) && ref[limit/2,-limit/2]='…'
    local out="%4F$mark${ref//\%/%%}"
    [[ -n $VCS_STATUS_ACTION ]] && out+=" %1F${VCS_STATUS_ACTION//\%/%%}"
    (( VCS_STATUS_COMMITS_BEHIND )) && out+=" %3F↓$VCS_STATUS_COMMITS_BEHIND"
    (( VCS_STATUS_COMMITS_AHEAD )) && out+=" %6F↑$VCS_STATUS_COMMITS_AHEAD"
    if (( VCS_STATUS_NUM_CONFLICTED )); then
      out+=' %1F!'
    elif (( VCS_STATUS_NUM_STAGED || VCS_STATUS_NUM_UNSTAGED || VCS_STATUS_NUM_UNTRACKED )); then
      out+=' %3F•'
    elif (( VCS_STATUS_HAS_UNSTAGED == -1 )); then
      out+=' %8F…'
    fi
    (( $1 )) || out="%8F${mark}${ref//\%/%%} …"
    typeset -g cove_status=$out
  }
  functions -M cove_git 2>/dev/null
  typeset -g POWERLEVEL9K_VCS_CONTENT_EXPANSION='${$((cove_git(1)))+${cove_status}}'
  typeset -g POWERLEVEL9K_VCS_LOADING_CONTENT_EXPANSION='${$((cove_git(0)))+${cove_status}}'

  # Background jobs: a small accent marker.
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_VERBOSE=false
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_FOREGROUND=$accent
  typeset -g POWERLEVEL9K_BACKGROUND_JOBS_VISUAL_IDENTIFIER_EXPANSION='&'

  # Python venv name.
  typeset -g POWERLEVEL9K_VIRTUALENV_FOREGROUND=$green
  typeset -g POWERLEVEL9K_VIRTUALENV_SHOW_PYTHON_VERSION=false
  typeset -g POWERLEVEL9K_VIRTUALENV_{LEFT,RIGHT}_DELIMITER=

  # user@host: hidden locally, shown over SSH and as root.
  typeset -g POWERLEVEL9K_CONTEXT_ROOT_TEMPLATE="%F{$red}%n%F{$muted}@%m%f"
  typeset -g POWERLEVEL9K_CONTEXT_TEMPLATE="%F{$muted}%n@%m%f"
  typeset -g POWERLEVEL9K_CONTEXT_{DEFAULT,SUDO}_CONTENT_EXPANSION=

  typeset -g POWERLEVEL9K_TRANSIENT_PROMPT=same-dir
  typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
  typeset -g POWERLEVEL9K_DISABLE_HOT_RELOAD=true

  (( ! $+functions[p10k] )) || p10k reload
}

typeset -g POWERLEVEL9K_CONFIG_FILE=${${(%):-%x}:a}

(( ${#p10k_config_opts} )) && setopt ${p10k_config_opts[@]}
'builtin' 'unset' 'p10k_config_opts'
