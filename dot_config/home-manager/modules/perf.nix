{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Kernel profiling
    perf

    bpftrace

    # Tracing
    strace
    ltrace

    # Memory & cache profiling
    valgrind
    heaptrack
    gperftools

    # Sampling profilers
    samply
    tracy

    # Flame graphs
    flamegraph
    cargo-flamegraph

    # Visualization
    hotspot
    sysprof

    # System-level stats
    sysstat
    iotop
    lsof
  ];
}
