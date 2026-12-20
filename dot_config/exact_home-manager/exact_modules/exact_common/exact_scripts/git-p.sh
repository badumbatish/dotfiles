# git p [<branch> | <checkout args>...]
#
# Checkout, but worktree-aware: if the branch is already checked out in
# another worktree (where `git checkout` would fail with "already used by
# worktree at ..."), detach that worktree so the branch is free, then check
# it out here. The worktree running `git p` takes priority.
# With no args, pick a local branch with fzf.

# Path of the worktree that has refs/heads/$1 checked out, or nothing.
worktree_for_branch() {
    git worktree list --porcelain |
        awk -v ref="refs/heads/$1" '
            /^worktree / { path = substr($0, 10) }
            $0 == "branch " ref { print path; exit }
        '
}

# `git branch` prefixes: "* " current, "+ " checked out in another worktree.
pick_branch() {
    git branch | fzf | sed 's/^..//'
}

if [ $# -eq 0 ]; then
    branch=$(pick_branch)
    [ -n "$branch" ] || exit 0
    set -- "$branch"
fi

# Only a lone branch name can be "in use by a worktree"; anything else
# (-b new, -- file, multiple args) goes straight to checkout.
if [ $# -eq 1 ] && git show-ref --verify --quiet "refs/heads/$1"; then
    wt=$(worktree_for_branch "$1")
    if [ -n "$wt" ] && [ "$wt" != "$(git rev-parse --show-toplevel)" ]; then
        # Detaching at the same commit only moves HEAD: the other worktree's
        # files, index and uncommitted changes are left exactly as they were.
        git -C "$wt" switch --quiet --detach
        echo "git p: detached $wt from $1" >&2
    fi
fi

exec git checkout "$@"
