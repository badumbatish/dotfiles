{ ... }:
{
  programs.newsboat = {
    enable = true;

    urls = [
      # { url = "https://example.com/feed.xml"; tags = [ "example" ]; }
    ];

    extraConfig = ''
      auto-reload yes
      reload-time 60
      refresh-on-startup yes
      show-read-feeds no
      show-read-articles no

      bind-key j down
      bind-key k up
      bind-key J next-feed
      bind-key K prev-feed
    '';
  };
}
