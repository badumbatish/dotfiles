{ ... }:
{
  programs.newsboat = {
    enable = true;

    urls = [
      { url = ''"query:All Reddit:tags # \"reddit\""''; }
      { url = "https://www.reddit.com/r/Fire/.rss"; tags = [ "reddit" "fire" ]; }
      { url = "https://www.reddit.com/r/FIREyFemmes/.rss"; tags = [ "reddit" "fire" ]; }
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
      bind-key l open
      bind-key h quit
    '';
  };
}
