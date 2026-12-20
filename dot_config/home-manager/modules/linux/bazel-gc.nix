{ pkgs, lib, ... }:
# Daily cap on Bazel output bases; see scripts/bazel-gc.sh for the policy.
# Run by hand with `bazel-gc` (DRY_RUN=1 bazel-gc to preview).
let
  bazel-gc = pkgs.writeShellApplication {
    name = "bazel-gc";
    runtimeInputs = [ pkgs.coreutils ];
    text = builtins.readFile ./scripts/bazel-gc.sh;
  };
in
{
  home.packages = [ bazel-gc ];

  systemd.user.services.bazel-gc = {
    Unit.Description = "Remove stale or oversized Bazel output bases";
    Service = {
      Type = "oneshot";
      ExecStart = lib.getExe bazel-gc;
      Nice = 19;
      IOSchedulingClass = "idle";
    };
  };

  systemd.user.timers.bazel-gc = {
    Unit.Description = "Daily Bazel output base cleanup";
    Timer = {
      OnCalendar = "daily";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
