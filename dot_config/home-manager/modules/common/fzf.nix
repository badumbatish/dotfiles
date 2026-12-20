{ ... }:
{
  # fzf assumes a dark terminal unless told otherwise, which draws a near-black
  # selected row and gutter on kitty's ayu_light. Applies to every fzf picker
  # (git p, sesh, tg, ctrl-r/ctrl-t).
  home.sessionVariables.FZF_DEFAULT_OPTS = "--color=light";
}
