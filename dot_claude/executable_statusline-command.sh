#!/bin/bash
# Claude Code status line — 2-line layout with color:
#   Model: <name>  Ctx: <tokens>  ⎇ <branch>  Session: <dur>
#   cwd: <directory>

# --- ANSI colors ---
RST='\033[0m'
DIM='\033[2m'
BOLD='\033[1m'
CYAN='\033[36m'
YELLOW='\033[33m'
BLUE='\033[34m'
MAGENTA='\033[35m'

# Read all stdin; if empty, just print a fallback
input=$(cat)
if [ -z "$input" ]; then
    printf "${DIM}Model:${RST} unknown  ${DIM}Ctx:${RST} 0\n${DIM}cwd:${RST} %s" "$(pwd)"
    exit 0
fi

# Parse JSON with python3 — if python3 fails, use safe defaults
model=""
cwd=""
ctx_tokens=0
duration_ms=0

eval "$(echo "$input" | python3 -c '
import json, sys, shlex
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(0)

model = (d.get("model") or {}).get("display_name", "")
cwd = (d.get("workspace") or {}).get("current_dir", "")

cw = d.get("context_window") or {}
total_in = cw.get("total_input_tokens", 0)
total_out = cw.get("total_output_tokens", 0)
ctx_tokens = total_in + total_out

cost = d.get("cost") or {}
duration_ms = cost.get("total_duration_ms", 0)

print(f"model={shlex.quote(model)}")
print(f"cwd={shlex.quote(cwd)}")
print(f"ctx_tokens={int(ctx_tokens)}")
print(f"duration_ms={int(duration_ms)}")
' 2>/dev/null)" || true

# --- Format context tokens (e.g. 18.6k, 1.2M) ---
fmt_tokens() {
    local n="${1:-0}"
    if [ "$n" -ge 1000000 ] 2>/dev/null; then
        python3 -c "print(f'{$n/1000000:.1f}M')" 2>/dev/null || echo "${n}"
    elif [ "$n" -ge 1000 ] 2>/dev/null; then
        python3 -c "print(f'{$n/1000:.1f}k')" 2>/dev/null || echo "${n}"
    else
        echo "${n}"
    fi
}

# --- Format duration (e.g. 2hr 15m, 45m, 30s) ---
fmt_duration() {
    local ms="${1:-0}"
    [[ "$ms" =~ ^[0-9]+$ ]] || ms=0
    local total_sec=$((ms / 1000))
    local hrs=$((total_sec / 3600))
    local mins=$(( (total_sec % 3600) / 60 ))
    local secs=$((total_sec % 60))

    if [ "$hrs" -gt 0 ]; then
        echo "${hrs}hr ${mins}m"
    elif [ "$mins" -gt 0 ]; then
        echo "${mins}m ${secs}s"
    else
        echo "${secs}s"
    fi
}

# --- Git branch (only if cwd is valid and inside a git repo) ---
branch=""
if [ -n "$cwd" ] && [ -d "$cwd" ]; then
    if git -C "$cwd" rev-parse --git-dir >/dev/null 2>&1; then
        branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null || true)
        [ -z "$branch" ] && branch="detached"
    fi
fi

# --- Build lines ---
ctx_fmt=$(fmt_tokens "${ctx_tokens:-0}")
dur_fmt=$(fmt_duration "${duration_ms:-0}")

# Line 1: Model + Context + Git branch + Session duration
line1="${DIM}Model:${RST} ${BOLD}${CYAN}${model:-unknown}${RST}"
line1="${line1}  ${DIM}Ctx:${RST} ${YELLOW}${ctx_fmt}${RST}"
[ -n "$branch" ] && line1="${line1}  ${MAGENTA}⎇ ${branch}${RST}"
line1="${line1}  ${DIM}Session:${RST} ${BOLD}${dur_fmt}${RST}"

# Line 2: Working directory
line2="${DIM}cwd:${RST} ${BLUE}${cwd:-$(pwd)}${RST}"

printf "${line1}\n${line2}"
