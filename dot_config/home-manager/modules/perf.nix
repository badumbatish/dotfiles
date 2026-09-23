{ pkgs, lib, ... }:
{
  home.packages = with pkgs; [
    # Sampling profilers
    samply
    tracy

    # Flame graphs
    flamegraph
    cargo-flamegraph

    lsof
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    # Kernel profiling (Linux only)
    perf
    bpftrace

    # Tracing
    strace
    ltrace

    # Memory & cache profiling
    valgrind
    heaptrack
    gperftools

    # Visualization
    hotspot
    sysprof

    # System-level stats
    sysstat
    iotop
  ];
}
