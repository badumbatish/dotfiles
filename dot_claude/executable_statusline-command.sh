#!/bin/bash
# Claude Code status line — 2-line layout with color:
#   Model: <name>  TotalCtx: <tokens>  Cost: $<usd>  ⎇ <branch>  Session: <dur>
#   cwd: <directory>

# --- ANSI colors ---
RST=$'\033[0m'
CYAN=$'\033[36m'
YELLOW=$'\033[33m'
BLUE=$'\033[34m'
MAGENTA=$'\033[35m'

# Read JSON data that Claude Code sends to stdin
input=$(cat)
if [ -z "$input" ]; then
    printf '%s\n%s' "${RST}Model: unknown  TotalCtx: 0  Cost: \$0.00  Session: 0s" "${RST}cwd: $(pwd)"
    exit 0
fi

# Defaults
model=""
cwd=""
ctx_fmt="0"
duration_ms=0
cost_usd="0.00"

# Parse JSON with jq (fast ~5ms), read via NUL-delimited stream — no eval needed
# Fall back to python3 if jq is missing
if command -v jq >/dev/null 2>&1; then
    {
        IFS= read -r -d '' model
        IFS= read -r -d '' cwd
        IFS= read -r -d '' ctx_fmt
        IFS= read -r -d '' duration_ms
        IFS= read -r -d '' cost_usd
    } < <(echo "$input" | jq -j '
        def fmt_tokens:
            if . >= 1000000 then (. / 1000000 * 10 | round / 10 | tostring) + "M"
            elif . >= 1000 then (. / 1000 * 10 | round / 10 | tostring) + "k"
            else tostring
            end;

        def fmt_cost:
            if . >= 1.0 then ("$" + (. * 100 | round / 100 | tostring | if test("\\.") then . else . + ".00" end))
            elif . >= 0.01 then ("$" + (. * 1000 | round / 1000 | tostring | if test("\\.") then . else . + ".000" end))
            else ("$" + (. * 10000 | round / 10000 | tostring | if test("\\.") then . else . + ".0000" end))
            end;

        ((.model // {}).display_name // ""),
        "\u0000",
        ((.workspace // {}).current_dir // ""),
        "\u0000",
        (((.context_window // {}).total_input_tokens // 0) + ((.context_window // {}).total_output_tokens // 0) | fmt_tokens),
        "\u0000",
        ((.cost // {}).total_duration_ms // 0 | tostring),
        "\u0000",
        ((.cost // {}).total_cost_usd // 0 | fmt_cost),
        "\u0000"
    ' 2>/dev/null) || true
else
    eval "$(echo "$input" | python3 -c '
import json, sys, shlex
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(0)

model = (d.get("model") or {}).get("display_name", "")
cwd = (d.get("workspace") or {}).get("current_dir", "")

cw = d.get("context_window") or {}
ctx = cw.get("total_input_tokens", 0) + cw.get("total_output_tokens", 0)
cost_obj = d.get("cost") or {}
duration_ms = cost_obj.get("total_duration_ms", 0)
total_cost = cost_obj.get("total_cost_usd", 0.0)

if ctx >= 1000000:
    ctx_s = f"{ctx/1000000:.1f}M"
elif ctx >= 1000:
    ctx_s = f"{ctx/1000:.1f}k"
else:
    ctx_s = str(int(ctx))

if total_cost >= 1.0:
    cost_s = f"${total_cost:.2f}"
elif total_cost >= 0.01:
    cost_s = f"${total_cost:.3f}"
else:
    cost_s = f"${total_cost:.4f}"

print(f"model={shlex.quote(model)}")
print(f"cwd={shlex.quote(cwd)}")
print(f"ctx_fmt={shlex.quote(ctx_s)}")
print(f"duration_ms={int(duration_ms)}")
print(f"cost_usd={shlex.quote(cost_s)}")
' 2>/dev/null)" || true
fi

# --- Format duration (pure bash, no forks) ---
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

# --- Truncate long paths: ~/very/long/.../to/project ---
truncate_path() {
    local p="$1" max="${2:-50}"
    p="${p/#$HOME/~}"
    if [ "${#p}" -le "$max" ]; then
        echo "$p"
        return
    fi
    # Keep first segment + last 2 segments
    local first="${p%%/*}"
    [ -z "$first" ] && first=""
    local last2
    last2="$(echo "$p" | rev | cut -d/ -f1-2 | rev)"
    echo "${first}/.../$(echo "$p" | rev | cut -d/ -f1-2 | rev)"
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
: "${ctx_fmt:=0}"
: "${cost_usd:=\$0.00}"
dur_fmt=$(fmt_duration "${duration_ms:-0}")
short_cwd=$(truncate_path "${cwd:-$(pwd)}" 50)

# Leading RST overrides Claude Code's dim styling on the status area
line1="${RST}Model: ${CYAN}${model:-unknown}${RST}"
line1="${line1}  TotalCtx: ${YELLOW}${ctx_fmt}${RST}"
line1="${line1}  Cost: ${YELLOW}${cost_usd}${RST}"
[ -n "$branch" ] && line1="${line1}  ${MAGENTA}⎇ ${branch}${RST}"
line1="${line1}  Session: ${CYAN}${dur_fmt}${RST}"

line2="${RST}cwd: ${BLUE}${short_cwd}${RST}"

printf '%s\n%s' "$line1" "$line2"
