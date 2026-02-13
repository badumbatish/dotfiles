#!/bin/bash

# Read JSON input from stdin, parse with python (jq may not be installed)
input=$(cat)

eval "$(echo "$input" | python3 -c '
import json, sys
d = json.load(sys.stdin)
model = (d.get("model") or {}).get("display_name") or ""
cwd = (d.get("workspace") or {}).get("current_dir") or ""
ctx = (d.get("context_window") or {}).get("used_percentage") or 0
cost = (d.get("cost") or {}).get("total_cost_usd") or 0
print(f"model={model!r}")
print(f"cwd={cwd!r}")
print(f"ctx_pct={ctx!r}")
print(f"cost={cost!r}")
' 2>/dev/null)"

# Fallback cwd
if [ -z "$cwd" ]; then
    cwd=$(pwd)
fi

folder=$(basename "$cwd")

# Format cost
cost_info=""
if [ -n "$cost" ] && [ "$cost" != "0" ]; then
    cost_info="\$${cost}"
fi

# Context usage
ctx_info=""
if [ -n "$ctx_pct" ] && [ "$ctx_pct" != "0" ]; then
    ctx_info="ctx:${ctx_pct}%"
fi

# Git information
git_info=""
if git -C "$cwd" rev-parse --git-dir > /dev/null 2>&1; then
    branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null || echo "detached")
    commit=$(git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)

    changes=""
    if ! git -C "$cwd" --no-optional-locks diff-index --quiet --cached HEAD -- 2>/dev/null; then
        changes="${changes}+"
    fi
    if ! git -C "$cwd" --no-optional-locks diff-files --quiet 2>/dev/null; then
        changes="${changes}*"
    fi
    if [ -n "$(git -C "$cwd" --no-optional-locks ls-files --others --exclude-standard 2>/dev/null | head -1)" ]; then
        changes="${changes}?"
    fi

    git_info="${branch}@${commit}${changes}"
fi

# Build status line with " | " separator
parts=()
[ -n "$folder" ] && parts+=("$folder")
[ -n "$model" ] && parts+=("$model")
[ -n "$git_info" ] && parts+=("$git_info")
[ -n "$ctx_info" ] && parts+=("$ctx_info")
[ -n "$cost_info" ] && parts+=("$cost_info")

result=""
for i in "${!parts[@]}"; do
    if [ "$i" -gt 0 ]; then
        result="${result} | "
    fi
    result="${result}${parts[$i]}"
done

printf "%s" "$result"
