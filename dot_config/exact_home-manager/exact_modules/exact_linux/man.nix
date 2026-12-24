{ pkgs, ... }:
{
  # Nix only ships the man pages of packages that are actually installed, so
  # the reference sections (syscalls, libc, kernel interfaces, file formats,
  # overview pages) are missing unless the Linux man-pages project itself is
  # installed. Nothing on the NixOS side enables `documentation.dev`, so pull
  # them in here.
  # Not linux-manual (kernel API docs, section 9): its ~80k pages were ~84% of
  # everything indexed, so mandb took minutes on every switch.
  home.packages = with pkgs; [
    man-pages        # Linux man-pages project: sections 2, 3, 4, 5, 7
    man-pages-posix  # POSIX spec: sections 1p, 3p
  ];

  programs.man = {
    enable = true;
    # Builds the man-db index on switch so `apropos` / `man -k` / `whatis`
    # see every installed page instead of reporting nothing appropriate.
    generateCaches = true;
  };
}
