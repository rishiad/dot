_ctrl_g_commands() {
  local rest="$1" block language outside line
  local -a lines commands

  if [[ "$rest" == *'```'* ]]; then
    while [[ "$rest" == *'```'* ]]; do
      outside=${rest%%'```'*}
      [[ "$outside" != *'`'* && "$outside" != *'<final>'* && "$outside" != *'</final>'* ]] || return 1
      rest=${rest#*'```'}
      [[ "$rest" == *'```'* ]] || return 1
      block=${rest%%'```'*}
      rest=${rest#*'```'}
      [[ "$block" == *$'\n' ]] || return 1
      language=${block%%$'\n'*}
      [[ -z "$language" || "$language" == zsh || "$language" == sh || "$language" == bash || "$language" == shell ]] || return 1
      block=${block#*$'\n'}
      [[ "$block" == *$'\n' ]] || return 1
      block=${block%$'\n'}
      lines+=("${(@f)block}")
    done
    [[ "$rest" != *'`'* && "$rest" != *'<final>'* && "$rest" != *'</final>'* ]] || return 1
  else
    lines=("${(@f)rest}")
  fi

  for line in "${lines[@]}"; do
    [[ -n "$line" ]] || continue
    if [[ "$line" == \`*\` ]]; then
      line=${line#\`}
      line=${line%\`}
    fi
    [[ -n "$line" && "$line" != *'<final>'* && "$line" != *'</final>'* ]] || return 1
    zsh -fnc "$line" 2>/dev/null || return 1
    commands+=("$line")
  done

  (( ${#commands} )) || return 1
  print -rl -- "${commands[@]}"
}

_ctrl_g() {
  setopt localoptions localtraps no_monitor
  local request="$BUFFER"
  local result commands_text generation_request session_dir attempt pid=0 pi_status picker_status provider_error frame=1 generation_failed=0 generating=0
  local -a spinner=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏') candidates
  local -a saved_region_highlight=("${region_highlight[@]}")

  [[ -z "$request" ]] && return

  session_dir=$(mktemp -d "${TMPDIR:-/tmp}/ctrl-g.XXXXXXXX") || {
    zle -M "Command generation failed"
    return 1
  }

  trap 'return 130' INT
  {
    generation_request="$request"
    for attempt in 1 2; do
      generating=1
      pi --mode json \
        --model deepseek/deepseek-flash \
        --thinking off \
        --session "$session_dir/session.jsonl" \
        --no-extensions \
        --no-skills \
        --no-mcp \
        --tools bash \
        --system-prompt "$(cat <<'PROMPT'
    Generate zsh commands from natural language. Never execute the requested operation.
    For codebase requests, use bash to inspect the repo before answering. Prefer its native tools. Consult local help when syntax is uncertain.
    Return exactly one command by default. Offer up to 3 only when the user requests alternatives or when materially different approaches exist without a clear best choice. Never provide variations of the same solution. Output one executable command per line, without formatting or explanation.
    Examples:
    Request: show my 20 largest files recursively
    Reply:
    find . -type f -exec du -k {} + | sort -nr | head -20
    Request: find my mutable jj commits that modified the parser
    Reply:
    jj log -r 'mine() & mutable() & files("src/parser")'
    Request: compress recording.mov for sharing without losing too much quality
    Reply:
    ffmpeg -i recording.mov -c:v libx264 -crf 23 -preset medium -c:a aac upload.mp4
PROMPT
      )" \
      -- "$generation_request" >"$session_dir/output" 2>"$session_dir/error" &

      pid=$!

      while kill -0 "$pid" 2>/dev/null; do
        BUFFER="$request ${spinner[frame]}"
        CURSOR=${#BUFFER}
        region_highlight=("${saved_region_highlight[@]}" "0 ${#request} fg=242")
        zle -R
        (( frame = frame % ${#spinner} + 1 ))
        sleep 0.1
      done

      if wait "$pid"; then
        pi_status=0
      else
        pi_status=$?
      fi
      pid=0

      provider_error=$(jq -nr 'reduce inputs as $event (""; if $event.type == "agent_end" then ([ $event.messages[]? | select(.role == "assistant") ] | last | if .stopReason == "error" or .stopReason == "aborted" then .errorMessage // "" else "" end) else . end)' "$session_dir/output" 2>/dev/null) || provider_error=''
      if [[ -n "$provider_error" ]] || (( pi_status )); then
        generation_failed=1
        break
      fi

      result=$(jq -ner 'reduce inputs as $event (""; if $event.type == "agent_end" then ([ $event.messages[]? | select(.role == "assistant") ] | last | .content // [] | map(select(.type == "text") | .text) | join("")) else . end)' "$session_dir/output" 2>>"$session_dir/error") || {
        generation_failed=1
        break
      }
      commands_text=$(_ctrl_g_commands "$result") && {
        candidates=("${(@f)commands_text}")
        break
      }
      generation_request="Invalid output. Return one valid zsh command per line, without formatting or explanation. Prefer exactly one."
    done

    generating=0
    region_highlight=("${saved_region_highlight[@]}")

    BUFFER="$request"
    CURSOR=${#BUFFER}
    if (( generation_failed || ${#candidates} == 0 )); then
      if (( generation_failed )); then
        [[ -n "$provider_error" ]] || provider_error=$(<"$session_dir/error")
        zle -M "${provider_error:-Command generation failed}"
      elif [[ -z "${result//[[:space:]]/}" ]]; then
        zle -M "No command generated"
      else
        zle -M "Command generation failed"
      fi
      return 1
    fi

    if (( ${#candidates} == 1 )); then
      result=$candidates[1]
    else
      (( $+commands[fzf] )) || { zle -M "Command generation failed"; return 1; }
      zle -I
      result=$(printf '%s\n' "${candidates[@]}" | fzf --height=40% --layout=reverse --no-sort --prompt='Command> ')
      picker_status=$?
      if (( picker_status == 130 )); then
        zle redisplay
        return 0
      fi
      if (( picker_status )) || [[ -z "$result" || "$result" == *$'\n'* ]] || ! zsh -fnc "$result" 2>/dev/null; then
        zle -M "Command generation failed"
        return 1
      fi
    fi

    BUFFER="$result"
    CURSOR=${#BUFFER}
    zle redisplay
  } always {
    if (( pid )); then
      kill -KILL "$pid" 2>/dev/null
      wait "$pid" 2>/dev/null
    fi
    region_highlight=("${saved_region_highlight[@]}")
    if (( generating )); then
      BUFFER="$request"
      CURSOR=${#BUFFER}
      zle -R
    fi
    rm -rf -- "$session_dir"
  }
}

zle -N _ctrl_g
bindkey '^G' _ctrl_g
