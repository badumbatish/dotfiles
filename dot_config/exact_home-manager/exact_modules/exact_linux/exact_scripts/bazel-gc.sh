# bazel-gc: cap Bazel's per-workspace output bases.
#
# Bazel has no size limit for output bases: every distinct configuration gets
# its own bazel-out/<config>-ST-<hash>/ tree and nothing ever removes it. The
# disk cache has --experimental_disk_cache_gc_max_size (see ~/.bazelrc), but
# that does not touch output bases, which reached 1.4 TB on /build.
#
# For each output base (a directory holding a DO_NOT_BUILD_HERE file) under
# $BAZEL_GC_ROOT, skipping any whose Bazel server is running:
#   - workspace directory gone, idle > MAX_IDLE_DAYS: delete the output base.
#   - idle > MAX_IDLE_DAYS:                           delete its execroot.
# There is deliberately no size cap: it would wipe a workspace in active use.
# If one grows too big, run `bazel clean` in it by hand.
# Deleting the execroot is what `bazel clean` does; downloaded external repos
# stay, and the next build refills from the disk cache. Doing it directly
# avoids starting a Bazel server per workspace, and works when the workspace
# no longer has a MODULE.bazel.
#
# "Idle" is the newest mtime among lock, command.profile.gz and action_cache,
# which Bazel touches on every command.
#
# Environment: BAZEL_GC_ROOT (default ~/.cache/bazel), MAX_IDLE_DAYS (7),
# DRY_RUN=1 to only print what would happen.

root=${BAZEL_GC_ROOT:-$HOME/.cache/bazel}
max_idle_days=${MAX_IDLE_DAYS:-7}
dry_run=${DRY_RUN:-0}

now=$(date +%s)
max_idle_s=$((max_idle_days * 86400))

# Bazel writes read-only outputs, so make a tree writable before removing it.
remove() {
  if [ "$dry_run" = 1 ]; then
    echo "  would remove $1"
  else
    chmod -R u+w -- "$1" 2>/dev/null || true
    rm -rf -- "$1"
  fi
}

last_used() {
  local newest=0 f t
  for f in "$1/lock" "$1/command.profile.gz" "$1/action_cache"; do
    [ -e "$f" ] || [ -L "$f" ] || continue
    t=$(stat -c %Y -- "$f")
    [ "$t" -gt "$newest" ] && newest=$t
  done
  echo "$newest"
}

server_running() {
  local pidfile="$1/server/server.pid.txt" pid
  [ -f "$pidfile" ] || return 1
  pid=$(cat -- "$pidfile")
  [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null
}

shopt -s nullglob
for marker in "$root"/*/DO_NOT_BUILD_HERE "$root"/_bazel_*/*/DO_NOT_BUILD_HERE; do
  ob=$(dirname -- "$marker")
  ws=$(cat -- "$marker")
  if server_running "$ob"; then
    echo "skip (server running): $ob [$ws]"
    continue
  fi
  idle=$((now - $(last_used "$ob")))
  idle_days=$((idle / 86400))

  if [ ! -d "$ws" ] && [ "$idle" -gt "$max_idle_s" ]; then
    echo "workspace gone, idle ${idle_days}d: $ob [$ws]"
    remove "$ob"
    continue
  fi

  if [ -d "$ob/execroot" ] && [ "$idle" -gt "$max_idle_s" ]; then
    echo "idle ${idle_days}d: $ob [$ws]"
    remove "$ob/execroot"
  fi
done
