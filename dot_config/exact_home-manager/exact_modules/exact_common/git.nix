{ config, ... }:
{
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      side-by-side = true;
      line-numbers = true;
      hyperlinks = true;
      light = true;
    };
  };

  programs.lazygit = {
    enable = true;
    settings = {
      # When launched from nvim (lazygit.nvim), `e` closes the lazygit float
      # and opens the file in the parent nvim at the selected line, so LSP
      # (gd, K, ...) works on it. Outside nvim it falls back to plain nvim.
      os.editPreset = "nvim-remote";
      git.diffRenderers = [ { command = "delta --paging=never"; } ];
      # Ctrl-hjkl panel navigation lives in ./lazygit-nav.nix
    };
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "Jasmine Tang";
        email = "thisisjjasmine@gmail.com";
      };
      ui = {
        default-command = "log";
        pager = "delta";
        diff.format = "git";
      };
      "--scope" = [
        {
          "--when".repositories = [
            "~/Developer/igalia"
            "~/Compiler and tech/Igalia"
          ];
          user.email = "jjasmine@igalia.com";
        }
      ];
    };
  };

  # Hooks dir for Gerrit repos, which opt in through the private work config
  # included below; other repos keep ~/.git-hooks and never see the hook.
  home.file.".git-hooks-gerrit/commit-msg" = {
    source = ./git-hooks/gerrit-commit-msg;
    executable = true;
  };

  programs.git = {
    enable = true;
    signing.format = null;

    settings = {
      user = {
        name = "Jasmine Tang";
        email = "thisisjjasmine@gmail.com";
      };

      alias = {
        lg = "log --name-status --graph --color --pretty=format:'%Cred%h%Creset - %Cred%H%Creset  - %Cgreen%as%Creset - %C(yellow)%d%Creset %+C(bold blue)%an%Creset - %Cgreen%s%Creset '";
        br = "branch";
        sts = "status";
        co = "checkout";
        cb = "checkout -b";
        cm = "commit -m";
        # Worktree-aware checkout: see modules/common/scripts/git-p.sh
        p = "!git-p";
        ds = "diff --staged";
        dh = "diff HEAD~1 HEAD";
        rc = "rebase --continue";
        cc = "cherry-pick --continue";
        ra = "rebase --abort";
        aoe = "!git commit --amend --no-edit";
        fd = ''!f() { target=$(git rev-parse "''${1:-HEAD}") || return 1; git commit --fixup="$target" || return 1; if git rev-parse --verify --quiet "$target~1" >/dev/null; then base="$target~1"; else base="--root"; fi; GIT_SEQUENCE_EDITOR=: git rebase -i --autosquash --autostash $base; }; f'';
        split = ''!f() { c=$(git rev-parse "''${1:-HEAD}") || return 1; d=$(git rev-parse --git-dir) && echo "$c" > "$d/SPLIT_ORIG" || return 1; s0=$(git rev-parse -q --verify refs/stash); git stash push -m split-autostash || return 1; s1=$(git rev-parse -q --verify refs/stash); [ "$s0" != "$s1" ] && touch "$d/SPLIT_STASH"; if [ "$c" = "$(git rev-parse HEAD)" ]; then git reset HEAD^ || return 1; else GIT_SEQUENCE_EDITOR='sed -i "1s/^pick/edit/"' git rebase -i "$c~1" && git reset HEAD^ || return 1; fi; echo "Stage the change to extract (git add -p / git add <file>), then run: git split-done"; }; f'';
        split-done = ''!f() { d=$(git rev-parse --git-dir) && c=$(cat "$d/SPLIT_ORIG") || return 1; git commit && git read-tree "$c" || return 1; git diff --cached --quiet || git commit -C "$c" || return 1; if [ -d "$d/rebase-merge" ] || [ -d "$d/rebase-apply" ]; then git rebase --continue || return 1; fi; rm -f "$d/SPLIT_ORIG"; if [ -f "$d/SPLIT_STASH" ]; then rm -f "$d/SPLIT_STASH" && git stash pop; fi; }; f'';
        split-abort = ''!f() { d=$(git rev-parse --git-dir) || return 1; if [ -d "$d/rebase-merge" ] || [ -d "$d/rebase-apply" ]; then git add -A && git rebase --abort || return 1; else c=$(cat "$d/SPLIT_ORIG") || return 1; git reset --hard "$c" || return 1; fi; rm -f "$d/SPLIT_ORIG"; if [ -f "$d/SPLIT_STASH" ]; then rm -f "$d/SPLIT_STASH" && git stash pop; fi; }; f'';
        brsel = "!git branch | fzf | pbcopy";
        supdate = "submodule update --remote --rebase";
        sdiff = "!git diff && git submodule foreach git diff";
      };

      init.defaultBranch = "main";
      core = {
        hooksPath = "${config.home.homeDirectory}/.git-hooks";
        editor = "nvim";
      };
      diff = {
        colorMoved = "default";
        algorithm = "histogram";
      };
      merge.conflictstyle = "diff3";
      feature.manyFiles = true;
      http.cookiefile = "~/.gitcookies";
      # Igalia gitlab over HTTPS (SSH port is VPN-only): auth with a personal
      # access token, remembered in ~/.git-credentials after first use
      credential."https://gitlab.igalia.com".helper = "store";
      gerrit.createChangeId = false;
    };

    includes = [
      {
        condition = "gitdir:**/igalia/**";
        contents.user.email = "jjasmine@igalia.com";
      }
      {
        # git send-email through Igalia's mail server, only for repos whose
        # git dir is under ~/Developer/igalia. Settings are from
        # https://igalia.com/.well-known/autoconfig/mail/config-v1.1.xml
        condition = "gitdir:~/Developer/igalia/";
        contents.sendemail = {
          smtpServer = "mail.igalia.com";
          smtpServerPort = 465;
          smtpEncryption = "ssl";
          smtpUser = "jjasmine";
        };
      }
      {
        # Work-only settings (internal hosts, which repos use Gerrit) live in
        # the private repo cloned at ~/.config/nix (see chezmoi's
        # .chezmoiexternal.toml). Git skips the include if the file is absent.
        path = "${config.home.homeDirectory}/.config/nix/git/work.gitconfig";
      }
    ];
  };
}
