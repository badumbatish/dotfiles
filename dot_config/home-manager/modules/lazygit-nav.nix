# Spatial Ctrl-hjkl navigation between lazygit panels.
# Self-contained: delete this file (and nvim's lua/plugins/lazygit-nav.lua)
# to revert to lazygit's default keys.
#
# Lazygit's layout, which everything below is derived from:
#
#   [1] status   ┐
#   [2] files    │
#   [3] branches ├─ side column ──right──▶ [0] main view
#   [4] commits  │                ◀─left── (back to the panel you came from)
#   [5] stash    ┘
#
# Lazygit has no "focus panel N from context X" action, so directions map
# onto its own primitives, and edges are sealed with no-op custom commands
# (otherwise nextBlock/prevBlock wrap stash <-> status).
#
# Ctrl-h note: terminals send Ctrl-h as 0x08, which lazygit reads as
# <backspace>. Binding <backspace> would break deleting text in the commit
# box, so nvim's lazygit-nav.lua sends Ctrl-h as CSI-u (ESC[104;5u) instead,
# which lazygit decodes as <ctrl+h>. Outside nvim, use Esc for "back".
{ lib, ... }:
let
  # Side column, top to bottom (lazygit context names).
  sideColumn = [ "status" "files" "branches" "commits" "stash" ];

  keys = {
    up = "<ctrl+k>";
    down = "<ctrl+j>";
    left = "<ctrl+h>";
    right = "<ctrl+l>";
  };

  # direction -> [ lazygit universal action, its default keys to keep ]
  moves = {
    up = { action = "prevBlock"; defaults = [ "<left>" ]; };
    down = { action = "nextBlock"; defaults = [ "<right>" ]; };
    right = { action = "focusMainView"; defaults = [ "0" ]; };
    left = { action = "return"; defaults = [ "<esc>" ]; };
  };

  # Panels at the ends of the column have nothing beyond them in that direction.
  edges = {
    up = lib.head sideColumn;
    down = lib.last sideColumn;
  };

  universalBindings = lib.mapAttrs' (
    dir: m: lib.nameValuePair m.action (m.defaults ++ [ keys.${dir} ])
  ) moves;

  edgeGuards = lib.mapAttrsToList (dir: context: {
    key = keys.${dir};
    inherit context;
    command = "true";
    description = "nav: no panel ${dir} of ${context}";
  }) edges;
in
{
  programs.lazygit.settings = {
    keybinding = {
      universal = universalBindings;
      # Defaults are [<ctrl+j>, <alt-down>] / [<ctrl+k>, <alt-up>]; drop the
      # ctrl keys so the commits panel doesn't swallow down/up navigation.
      commits = {
        moveDownCommit = "<alt-down>";
        moveUpCommit = "<alt-up>";
      };
    };
    customCommands = edgeGuards;
  };
}
