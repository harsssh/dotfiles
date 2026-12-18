{ pkgs, lib, config, ... }:
let
  hasSigningKey = config.programs.git.signing.key != null;
in
{
  programs.lazygit = {
    enable = true;
    settings = {
      gui.nerdFontsVersion = "3";
      gui.showCommandLog = false;
      gui.expandFocusedSidePanel = true;
      git.diffRenderers = [
        {
          type = "extDiff";
          command = "difft --color=always";
        }
      ];
      git.overrideGpg = true;
      # 既定の nvim プリセットは +{{line}} で行へ移動するだけなので、差分の行を画面中央に表示するため zz を実行する。
      # nvim 内の Snacks.lazygit は snacks.nix の設定で開く
      os.edit = "nvim +JumpToFirstChange -- {{filename}}";
      os.editAtLine = ''nvim +{{line}} "+normal! zz" -- {{filename}}'';
    };
  };

  programs.gh = {
    enable = true;
    # 認証は従来どおり osxkeychain に任せ、git の credential helper を変えない
    gitCredentialHelper.enable = false;
    settings = {
      git_protocol = "https";
      aliases.co = "pr checkout";
    };
    extensions = [ pkgs.gh-stack ];
  };

  programs.git = {
    enable = true;

    settings = {
        user = {
          name = "Kentaro Mizuki";
          email = "66548698+harsssh@users.noreply.github.com";
        };
        alias = {
          lg = "log --all --topo-order --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold cyan)%aD%C(reset) %C(bold green)(%ar)%C(reset)%C(bold yellow)%d%C(reset)%n''          %C(white)%s%C(reset) %C(dim white)- %an%C(reset)'";
          f = "fetch --prune";
          difft = "!GIT_EXTERNAL_DIFF=difft git diff";
          pushf = "push --force-if-includes --force-with-lease";
          cp = "cherry-pick";
          rb = "rebase";
        };
        core = {
          editor = "nvim";
          autocrlf = "input";
          fsmonitor = true;
        };
        push = {
          default = "current";
          autoSetupRemote = true;
        };
        branch.autoSetupMerge = "simple";
        merge = {
          conflictStyle = "diff3";
          tool = "nvimdiff";
        };
        mergetool.keepBackup = false;
        rerere.enabled = true;
        pull.rebase = false;
        init.defaultBranch = "main";
        advice.mergeConflict = false;
        feature.manyFiles = true;
        log.abbrevCommit = true;
        filter.lfs = {
          clean = "git-lfs clean -- %f";
          smudge = "git-lfs smudge -- %f";
          process = "git-lfs filter-process";
          required = true;
        };
      gpg.format = lib.mkIf hasSigningKey "ssh";
    };
    signing.signByDefault = hasSigningKey;
  };
}
