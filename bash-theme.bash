# abhiyan.bash - a two-line Bash prompt theme

# Colors and prompt data are refreshed before each command prompt.
_ab_colors() {
  C1=$'\[\e[38;2;29;161;242m\]'
  C2=$'\[\e[38;2;0;255;255m\]'
  C3=$'\[\e[38;2;34;221;136m\]'
  C4=$'\[\e[38;2;255;0;0m\]'
  C5=$'\[\e[38;2;239;185;116m\]'
  STAGED_COLOR=$'\[\e[38;2;0;136;0m\]'
  YELLOW=$'\[\e[38;2;255;255;0m\]'
  C6=$'\[\e[97m\]'
  RESET=$'\[\e[0m\]'
  BLACK=$'\[\e[30m\]'
  NORMAL=$'\[\e[22m\]'
  BG1=$'\[\e[48;2;29;161;242m\]'
  BG2=$'\[\e[48;2;0;255;255m\]'
  BG5=$'\[\e[48;2;239;185;116m\]'
  BG6=$'\[\e[47m\]'
  BOLD=$'\[\e[1m\]'
  DIM=$'\[\e[38;2;102;68;68m\]'
}

# Use vi mode and match the terminal cursor shape to the current mode.
if [[ $- == *i* ]]; then
  set -o vi
  bind 'set keyseq-timeout 100'
  if [[ -n ${BLE_VERSION:-} ]]; then
    # ble.sh owns editing when present; use its cursor controls and put the
    # mode marker at the same multiline prompt position as Readline.
    ble-face -s auto_complete            fg=244,italic
    function ble/widget/abhiyan/menu-complete {
      _ab_completion_in_progress=1
      ble/widget/vi_imap/menu-complete "$@"; local status=$?
      if [[ ! $_ble_complete_menu_active && $_ble_decode_keymap == vi_imap ]]; then
        _ab_completion_in_progress=
        ble/complete/auto-complete.impl
      fi
      return "$status"
    }
    ble-bind -m vi_imap -f TAB abhiyan/menu-complete
    ble-bind -m vi_imap -f S-TAB 'abhiyan/menu-complete backward'
    ble-face -s syntax_command           fg=39,bold
    ble-face -s syntax_quoted            fg=42,italic
    ble-face -s syntax_quotation         fg=42,bold
    ble-face -s syntax_escape            fg=201,bold
    ble-face -s syntax_expr              fg=39
    ble-face -s syntax_error             fg=203,bold,underline
    ble-face -s syntax_varname           fg=214,bold
    ble-face -s syntax_param_expansion   fg=215,bold
    ble-face -s syntax_history_expansion fg=215,italic
    ble-face -s syntax_function_name     fg=141,bold
    ble-face -s syntax_comment           fg=244,italic
    ble-face -s syntax_glob              fg=198,bold
    ble-face -s syntax_brace             fg=37,bold
    ble-face -s syntax_tilde             fg=141,bold
    ble-face -s command_builtin_dot      fg=39,bold
    ble-face -s command_builtin          fg=39
    ble-face -s command_alias            fg=44,bold
    ble-face -s command_function         fg=141,bold
    ble-face -s command_file             fg=42
    ble-face -s command_keyword          fg=215,bold
    ble-face -s command_jobs             fg=215
    ble-face -s command_directory       fg=39,underline
    ble-face -s command_suffix           fg=42,bold
    ble-face -s command_suffix_new       fg=203,bold,underline
    ble-face -s argument_option          fg=44
    ble-face -s argument_error           fg=203,bold,underline
    ble-bind -m vi_imap --cursor 5
    ble-bind -m vi_nmap --cursor 1
    ble-bind -m vi_xmap --cursor 1
    ble-bind -m vi_smap --cursor 1
    function ble/widget/abhiyan/accept-or-newline {
      ble-edit/content/update-syntax
      if ble/syntax:bash/is-complete; then
        ble/widget/accept-line
      else
        ble/widget/vi_imap/newline
      fi
    }
    ble-bind -m vi_imap -f RET abhiyan/accept-or-newline
    ble-bind -m vi_imap -f C-m abhiyan/accept-or-newline
    bind 'set show-mode-in-prompt off'
    _ab_mode_marker='\q{abhiyan/vi-mode}'
    function ble/prompt/backslash:abhiyan/vi-mode {
      local mode=i
      if declare -F 'ble/keymap:vi/script/get-mode' >/dev/null; then
        ble/keymap:vi/script/get-mode
      fi
      case $mode in
        (i*|R*|$'\x12'*) ble/prompt/print $'\e[38;2;0;255;255m╰──○\e[0m' ;;
        (*) ble/prompt/print $'\e[38;2;239;185;116m╰──●\e[0m' ;;
      esac
    }
  else
    bind 'set show-mode-in-prompt on'
    bind 'set vi-ins-mode-string "\1\e[5 q\e[38;2;0;255;255m\2╰──○\1\e[0m\2"'
    bind 'set vi-cmd-mode-string "\1\e[1 q\e[38;2;239;185;116m\2╰──●\1\e[0m\2"'
    _ab_mode_marker=''
  fi
fi

# Readline applies the vi-mode marker to continuation prompts as well. Keep
# the continuation prompt to a single space after that marker.
PS2=' '

_ab_refresh_prompt() {
  local status_output repo_flags in_tree is_bare git_dir line kind xy branch='' staged=0 unstaged=0 untracked=0
  local git_text='' bare_text='' venv_text='' venv_plain='' prompt_suffix=''
  local cwd host rel base_len right_text right_len right_col fill i clock separator
  local last_status=${1:-0}
  local -a path_parts repo_info worktrees

  _ab_colors
  VIRTUAL_ENV_DISABLE_PROMPT=1
  export VIRTUAL_ENV_DISABLE_PROMPT

  repo_flags=$(git rev-parse --is-inside-work-tree --is-bare-repository --absolute-git-dir 2>/dev/null || :)
  mapfile -t repo_info <<< "$repo_flags"
  in_tree=${repo_info[0]:-}
  is_bare=${repo_info[1]:-}
  git_dir=${repo_info[2]:-}

  if [[ $in_tree == true ]]; then
    prompt_suffix=' ⚡'
    status_output=$(git status --porcelain=v2 --branch --untracked-files=all 2>/dev/null)
    while IFS= read -r line; do
      case $line in
        '# branch.head '*) branch=${line#\# branch.head }; [[ $branch == '(detached)' ]] && branch='' ;;
        '? '*) untracked=$((untracked + 1)) ;;
        1\ *|2\ *|u\ *)
          read -r kind xy _ <<< "$line"
          [[ ${xy:0:1} != . ]] && staged=$((staged + 1))
          [[ ${xy:1:1} != . ]] && unstaged=$((unstaged + 1))
          ;;
      esac
    done <<< "$status_output"
    git_text="${BOLD}${C5}${BG5}${BLACK} ${branch} "
    local git_plain=" ${branch} "
    if ((staged)); then git_text+="${STAGED_COLOR}${staged} "; git_plain+="${staged}+ "; fi
    if ((unstaged)); then git_text+="${BLACK}${unstaged} "; git_plain+="${unstaged}* "; fi
    if ((untracked)); then git_text+="${BLACK}${untracked}! "; git_plain+="${untracked}! "; fi
  else
    git_text=''
    local git_plain=''
  fi

  if [[ $is_bare == true ]]; then
    prompt_suffix=' ⚡'
    branch=$(git branch --show-current 2>/dev/null)
    worktrees=("$git_dir"/worktrees/*)
    local worktree_count=0
    if [[ -e ${worktrees[0]:-} ]]; then worktree_count=${#worktrees[@]}; fi
    bare_text="${BOLD}${C5}${BG5}${BLACK} "
    local bare_plain="  "
    if ((worktree_count == 0)); then
      bare_text+="${branch} "; bare_plain+="${branch} "
    else
      bare_text+="(${worktree_count}) ${branch} "; bare_plain+="(${worktree_count}) ${branch} "
    fi
  else
    local bare_plain=''
  fi

  local venv_name=''
  if [[ -n ${VIRTUAL_ENV:-} ]]; then
    venv_name=${VIRTUAL_ENV##*/}
    if [[ -n $git_text || -n $bare_text ]]; then
      venv_text="${C5}${BG6}${BG6}${BLACK}${BOLD}${venv_name} "
      venv_plain="${venv_name} "
    else
      venv_text="${BLACK}${BG6}${BG6}${BLACK}${BOLD}${venv_name} "
      venv_plain="${venv_name} "
    fi
  fi

  if [[ $PWD == "$HOME" ]]; then
    cwd='~'
  elif [[ $PWD == "$HOME/"* ]]; then
    rel=${PWD#"$HOME"/}
    IFS=/ read -r -a path_parts <<< "$rel"
    if ((${#path_parts[@]} > 2)); then
      cwd="~/${path_parts[${#path_parts[@]}-2]}/${path_parts[${#path_parts[@]}-1]}"
    else
      cwd="~/${rel}"
    fi
  else
    IFS=/ read -r -a path_parts <<< "$PWD"
    if ((${#path_parts[@]} > 2)); then
      cwd="${path_parts[${#path_parts[@]}-2]}/${path_parts[${#path_parts[@]}-1]}"
    else
      cwd=$PWD
    fi
  fi
  host=${HOSTNAME%%.*}
  base_len=$(( 10 + ${#USER} + ${#host} + ${#cwd} ))
  right_text=''
  ((last_status != 0)) && right_text="󰌑${last_status} "
  clock=$(date +%H:%M:%S)
  right_text+="$clock"
  right_len=${#right_text}
  right_col=$(( ${COLUMNS:-80} - right_len + 1 ))
  ((right_col < 1)) && right_col=1
  fill=$(( ${COLUMNS:-80} - base_len - ${#git_plain} - ${#bare_plain} - ${#venv_plain} ))
  ((fill < 1)) && fill=1
  separator=''
  for ((i=0; i<fill; i++)); do separator+='󰍴'; done

  PS1="╭──${BOLD}${BLACK}${BG1} ${USER}${BG2}${C1}${BLACK}${host}${RESET}${BOLD}${C2} ${BOLD}${YELLOW}${C3}${NORMAL} ${cwd} ${DIM}${separator}${git_text}${bare_text}${venv_text}${RESET}\n${_ab_mode_marker}${prompt_suffix}${RESET} "
  PS1+="\[\e[s\e[${right_col}G\]"
  if ((last_status != 0)); then PS1+="${C4}󰌑${last_status} ${RESET}"; fi
  PS1+="${clock}\[\e[u\]"
  return 0
}

_ab_prompt_command() {
  local status=$?
  _ab_refresh_prompt "$status"
}

# Capture the previous command's status before other prompt hooks run.
if [[ $(declare -p PROMPT_COMMAND 2>/dev/null) == 'declare -a PROMPT_COMMAND='* ]]; then
  _ab_prompt_hooks=()
  for _ab_prompt_hook in "${PROMPT_COMMAND[@]}"; do
    _ab_prompt_hook=${_ab_prompt_hook//; _ab_prompt_command/}
    _ab_prompt_hook=${_ab_prompt_hook//_ab_prompt_command; /}
    _ab_prompt_hook=${_ab_prompt_hook//_ab_prompt_command/}
    if [[ -n $_ab_prompt_hook ]]; then
      _ab_prompt_hooks+=("$_ab_prompt_hook")
    fi
  done
  PROMPT_COMMAND=(_ab_prompt_command "${_ab_prompt_hooks[@]}")
  unset _ab_prompt_hooks _ab_prompt_hook
else
  _ab_prompt_hooks=${PROMPT_COMMAND-}
  _ab_prompt_hooks=${_ab_prompt_hooks//; _ab_prompt_command/}
  _ab_prompt_hooks=${_ab_prompt_hooks//_ab_prompt_command; /}
  _ab_prompt_hooks=${_ab_prompt_hooks//_ab_prompt_command/}
  PROMPT_COMMAND="_ab_prompt_command${_ab_prompt_hooks:+; ${_ab_prompt_hooks}}"
  unset _ab_prompt_hooks
fi
