{ config, pkgs, ... }:
let
  baseDir = "${config.home.homeDirectory}/Developer";

  repos = [
    { url = "git@github.com:badumbatish/gccrs.git"; path = "github/gccrs"; }
  ];

  entries = builtins.concatStringsSep "\n"
    (map (r: "${r.url}\t${baseDir}/${r.path}") repos);

  hms-clone = pkgs.writeShellApplication {
    name = "hms-clone";
    runtimeInputs = [ pkgs.git ];
    text = ''
      failed=()
      while IFS=$'\t' read -r url path; do
        if [[ -d "$path/.git" ]]; then
          echo "skip  $path"
        else
          echo "clone $url -> $path"
          mkdir -p "$(dirname "$path")"
          if ! git clone "$url" "$path"; then
            echo "  FAIL: $url" >&2
            failed+=("$url")
          fi
        fi
      done <<'EOF'
${entries}
EOF
      if (( ''${#failed[@]} > 0 )); then
        echo >&2
        echo "failed to clone ''${#failed[@]} repo(s):" >&2
        printf '  %s\n' "''${failed[@]}" >&2
        exit 1
      fi
    '';
  };
in
{
  home.packages = [ hms-clone ];
}
