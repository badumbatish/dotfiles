# Build caches on their own 1.8T NVMe (nvme0n1, formerly an Arch install), so
# bazel/ccache churn does not compete with the root disk for I/O.
#
# Self-detecting: every unit here is guarded by a systemd Condition, so a host
# without the second drive boots with these units *skipped* rather than failed.
# Nix itself cannot make that call -- builtins.pathExists on /dev is rejected
# under a flake's pure evaluation -- so the detection has to happen at runtime,
# in systemd, not at eval time.
{ ... }:

let
  user = "jjasmine";

  # Each cache keeps its original path. Bind mounts rather than symlinks:
  # bazel bakes absolute paths into its output_base (execroot symlinks, action
  # metadata), so pointing it somewhere new makes every workspace re-resolve
  # from scratch and turns the 376G we moved into dead weight.
  caches = [
    {
      what = "/build/ccache";
      where = "/home/${user}/.ccache";
    }
    {
      what = "/build/bazel";
      where = "/home/${user}/.cache/bazel";
    }
    {
      what = "/build/bazel-disk-cache";
      where = "/home/${user}/.cache/bazel-disk-cache";
    }
  ];
in
{
  fileSystems."/build" = {
    device = "/dev/disk/by-label/build";
    fsType = "ext4";
    # nofail: a dead or pulled drive degrades to "no cache" rather than
    # dropping the machine into the initrd emergency shell.
    options = [ "noatime" "nofail" ];
  };

  # nofail keeps a missing drive from *blocking* boot, but the mount unit is
  # still started and still fails, leaving a failed unit and a degraded
  # systemd state. The condition makes it a clean skip instead.
  # build.mount is produced by systemd-fstab-generator, so this is a drop-in
  # (/etc/systemd/system/build.mount.d/) layered onto it rather than a unit
  # definition. systemd.units entries take raw unit text; unitConfig is only
  # available on the typed options like systemd.mounts below.
  systemd.units."build.mount" = {
    overrideStrategy = "asDropin";
    text = ''
      [Unit]
      ConditionPathExists=/dev/disk/by-label/build
    '';
  };

  # Declared as systemd.mounts rather than fileSystems because these need unit
  # options that fileSystems cannot express.
  #
  # Ordering is NOT automatic here, which is easy to get wrong: nixos/lib/utils.nix
  # has fsBefore check b'.device, but filesystems.nix only feeds that to a
  # toposort over the *fstab line order* and the initrd early-mount script.
  # The only thing it emits into systemd is x-systemd.requires-mounts-for=, and
  # only for `depends`. So a plain fileSystems bind on /build/... gets no
  # ordering against build.mount at all and races it on boot.
  #
  # After= (ordering) without Requires= is the deliberate choice: `depends`
  # would give RequiresMountsFor=/build, i.e. Requires= + After=, which turns
  # an absent drive into a "Dependency failed" job error. After= alone lets
  # /build have its chance, then lets the condition below make the call.
  systemd.mounts = map (c: {
    inherit (c) what where;
    type = "none";
    options = "bind";
    after = [ "build.mount" ];
    wantedBy = [ "local-fs.target" ];
    unitConfig.ConditionPathIsMountPoint = "/build";
  }) caches;
}
