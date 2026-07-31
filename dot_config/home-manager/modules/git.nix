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
      colorMoved = "default";
      light = true;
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
        p = ''!f() { if [ $# -gt 0 ]; then git checkout "$@"; else b=$(git branch | fzf | sed 's/^..//') && [ -n "$b" ] && git checkout "$b"; fi; }; f'';
        ds = "diff --staged";
        dh = "diff HEAD~1 HEAD";
        rc = "rebase --continue";
        cc = "cherry-pick --continue";
        ra = "rebase --abort";
        aoe = "!git commit --amend --no-edit";
        fd = ''!f() { target=$(git rev-parse "''${1:-HEAD}") || return 1; git commit --fixup="$target" && GIT_SEQUENCE_EDITOR=: git rebase -i --autosquash --autostash "$target~1"; }; f'';
        brsel = "!git branch | fzf | pbcopy";
        supdate = "submodule update --remote --rebase";
        sdiff = "!git diff && git submodule foreach git diff";
      };

      init.defaultBranch = "main";
      core = {
        hooksPath = "${config.home.homeDirectory}/.git-hooks";
        editor = "nvim";
      };
      merge.conflictstyle = "diff3";
      feature.manyFiles = true;
      http.cookiefile = "~/.gitcookies";
      gerrit.createChangeId = false;
    };

    includes = [
      {
        condition = "gitdir:**/igalia/**";
        contents.user.email = "jjasmine@igalia.com";
      }
      {
        condition = "gitdir:**/work/**";
        contents.gerrit.createChangeId = "always";
      }
    ];
  };
}
