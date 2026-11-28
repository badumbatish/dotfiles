#!/bin/sh
# Session history behind kitty alt+s (tmux prefix s).
#
#   session-history.sh record <session-name>...  sesh: sessions you go to, in order
#   session-history.sh back <client>             alt+s: go to the previous session
#
# History is the global tmux option @session_mru: session ids ("$7 $1 $0"),
# most recent first. Only your own actions write it (sesh, and back itself),
# never tmux hooks: orca's daemon attaches its own clients to sessions, and
# you usually move between sessions by attaching from kitty's shell with
# sesh rather than switching, so "what did some client attach to last" is
# the wrong signal. Sessions are addressed by id, never by name: names may
# contain ":" or ".", which tmux parses as window/pane separators.

max=50

id_of() {
    # ENVIRON, not awk -v: -v would turn "\" sequences in names into escapes
    tmux list-sessions -F '#{session_id}|#{session_name}' |
        n="$1" awk -F'|' '{ id = $1; sub(/^[^|]*\|/, ""); if ($0 == ENVIRON["n"]) { print id; exit } }'
}

record_id() {
    mru=$(tmux show-option -gqv @session_mru)
    new=$(printf '%s\n' "$1" $mru | awk 'NF && !seen[$0]++' | head -n "$max" | tr '\n' ' ')
    tmux set-option -g @session_mru "$new"
}

record() {
    for name in "$@"; do
        id=$(id_of "$name")
        [ -n "$id" ] && record_id "$id"
    done
}

back() {
    client=$1
    [ -n "$client" ] || client=$(tmux display-message -p '#{client_name}')
    current=$(tmux list-clients -F '#{client_name}|#{session_id}' |
        c="$client" awk -F'|' '$1 == ENVIRON["c"] { print $2; exit }')
    live=" $(tmux list-sessions -F '#{session_id}' | tr '\n' ' ')"

    target=
    for id in $(tmux show-option -gqv @session_mru); do
        [ "$id" = "$current" ] && continue
        case "$live" in *" $id "*) target=$id; break ;; esac
    done

    if [ -z "$target" ]; then
        tmux display-message -c "$client" "No previous session (sessions are remembered once you open them with sesh)"
        return
    fi
    # Current first, so the next alt+s comes back here even if you reached
    # this session some other way than sesh
    [ -n "$current" ] && record_id "$current"
    tmux switch-client -c "$client" -t "$target" && record_id "$target"
}

cmd=$1
[ $# -gt 0 ] && shift
case "$cmd" in
    record) record "$@" ;;
    back) back "$1" ;;
    *) echo "usage: $0 record <session-name>... | back <client>" >&2; exit 2 ;;
esac
