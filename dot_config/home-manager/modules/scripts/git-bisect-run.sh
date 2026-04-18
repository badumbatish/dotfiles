#!/usr/bin/env bash
# git-bisect-run: drive `git bisect` with a user-supplied reproducer.
#
# Usage:
#   git-bisect-run <good-ref> <bad-ref> <reproducer> [reproducer-args...]
#
# The reproducer is invoked at each bisect step from the repo root.
# Exit codes follow `git bisect run` conventions:
#   0         -> commit is good
#   1..124,   -> commit is bad
#   126,127
#   125       -> skip (cannot test this commit, e.g. build broken)
#   >=128     -> abort bisect
#
# On completion, prints the first bad commit and leaves the repo in a
# detached state at that commit. Run `git bisect reset` to restore.

set -euo pipefail

usage() {
    sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'
    exit 2
}

if [[ $# -lt 3 ]]; then
    usage
fi

good=$1
bad=$2
reproducer=$3
shift 3

if ! git rev-parse --git-dir >/dev/null 2>&1; then
    echo "error: not inside a git repository" >&2
    exit 1
fi

if ! git rev-parse --verify --quiet "$good^{commit}" >/dev/null; then
    echo "error: good ref '$good' is not a valid commit" >&2
    exit 1
fi
if ! git rev-parse --verify --quiet "$bad^{commit}" >/dev/null; then
    echo "error: bad ref '$bad' is not a valid commit" >&2
    exit 1
fi

if [[ ! -x $reproducer ]]; then
    if [[ -f $reproducer ]]; then
        echo "error: reproducer '$reproducer' is not executable (chmod +x it)" >&2
    else
        echo "error: reproducer '$reproducer' not found" >&2
    fi
    exit 1
fi

reproducer_abs=$(realpath "$reproducer")

trap 'git bisect log >/dev/null 2>&1 && \
      echo "note: leaving bisect state in place; run '\''git bisect reset'\'' when done." >&2' EXIT

git bisect start
git bisect good "$good"
git bisect bad "$bad"

# Reproducer failures are the *signal*, not an error: non-zero from the
# reproducer means `bad`, which is exactly what we're hunting for. And
# `git bisect run` itself can legitimately exit non-zero if the range
# can't be resolved (e.g. too many skips). In neither case should the
# harness's errexit abort us before the trap prints guidance.
set +e
git bisect run "$reproducer_abs" "$@"
rc=$?
set -e

exit "$rc"
