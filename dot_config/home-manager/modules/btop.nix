{ ... }:
{
  programs.btop = {
    enable = true;

    settings = {
      color_theme = "tokyo-night";
      vim_keys = true;
      rounded_corners = true;
      theme_background = false;
      truecolor = true;
      update_ms = 1000;
      proc_sorting = "cpu lazy";
      proc_tree = false;
      proc_gradient = true;
      cpu_graph_upper = "total";
      mem_graph = true;
      show_battery = true;
    };
  };
}
