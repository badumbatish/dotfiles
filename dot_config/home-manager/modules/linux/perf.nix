{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Sampling profilers
    samply
    tracy

    # Flame graphs
    flamegraph
    cargo-flamegraph

    lsof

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

    # Visualization
    hotspot
    sysprof

    # System-level stats
    sysstat
    iotop
  ];
}
