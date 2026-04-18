{ config, pkgs, ... }:
let
  baseDir = "${config.home.homeDirectory}/Developer";

  repos = [
    { url = "git@github.com:badumbatish/gccrs.git"; path = "github/gccrs"; }
    { url = "https://gcc.gnu.org/git/gcc.git";      path = "savannah/gcc"; }
    { url = "git@github.com:badumbatish/llvm-project.git"; path = "igalia/llvm-project"; }
  ];

  entries = builtins.concatStringsSep "\n"
    (map (r: "${r.url}\t${baseDir}/${r.path}") repos);

  hms-clone = pkgs.writeShellApplication {
    name = "hms-clone";
    runtimeInputs = [ pkgs.git ];
    text = ''
      jobs=''${HMS_CLONE_JOBS:-4}

      tmpdir=$(mktemp -d)
      trap 'rm -rf "$tmpdir"' EXIT
      : > "$tmpdir/failed"

      clone_one() {
        local url=$1 path=$2
        if [[ -d "$path/.git" ]]; then
          printf '[skip ] %s\n' "$path"
          return
        fi
        printf '[start] %s\n' "$path"
        mkdir -p "$(dirname "$path")"
        if git clone --progress "$url" "$path"; then
          printf '[done ] %s\n' "$path"
        else
          printf '[FAIL ] %s\n' "$path"
          printf '%s\n' "$url" >> "$tmpdir/failed"
        fi
      }

      active=0
      while IFS=$'\t' read -r url path; do
        [[ -z "$url" ]] && continue
        clone_one "$url" "$path" &
        active=$((active + 1))
        if (( active >= jobs )); then
          wait -n || true
          active=$((active - 1))
        fi
      done <<'EOF'
${entries}
EOF
      wait || true

      if [[ -s "$tmpdir/failed" ]]; then
        fail_count=$(wc -l < "$tmpdir/failed")
        echo >&2
        echo "failed to clone $fail_count repo(s):" >&2
        sed 's/^/  /' "$tmpdir/failed" >&2
        exit 1
      fi
    '';
  };
in
{
  home.packages = [ hms-clone ];
}
