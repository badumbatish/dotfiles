#!/usr/bin/env bash
# tg — interactive ripgrep across TableGen (*.td) files, powered by fzf.
# Usage: tg [INITIAL_QUERY] [PATH...]
#   Type to refine; Enter opens the hit in $EDITOR at the matching line.

RG_PREFIX="rg --column --line-number --no-heading --color=always --smart-case -g '*.td'"

INITIAL_QUERY="${1:-}"
if [ "$#" -gt 0 ]; then shift; fi
PATHS="$*"

# shellcheck disable=SC2086
selection=$(
  FZF_DEFAULT_COMMAND="$RG_PREFIX $(printf %q "$INITIAL_QUERY") $PATHS" \
  fzf --ansi \
      --disabled --query "$INITIAL_QUERY" \
      --bind "change:reload:sleep 0.1; $RG_PREFIX {q} $PATHS || true" \
      --delimiter : \
      --preview 'bat --color=always {1} --highlight-line {2}' \
      --preview-window 'up,60%,border-bottom,+{2}+3/3,~3' \
  || true
)

if [ -n "$selection" ]; then
  file=${selection%%:*}
  rest=${selection#*:}
  line=${rest%%:*}
  "${EDITOR:-nvim}" "$file" "+$line"
fi
