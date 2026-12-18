{ pkgs, lib, inputs, ... }:
{
  imports = [
    ./editorconfig.nix
    ./ghostty.nix
    ./git.nix
    ./neovim
    ./nix.nix
    ./claude.nix
    ./codex.nix
    ./shell.nix
    ./ssh.nix
    ./tmux.nix
    ./zsh.nix
    ./1password.nix
  ];

  programs.bash.enable = true;

  home.stateVersion = "24.11";
  home.packages = with pkgs; [
    # Fonts
    moralerspace
    nerd-fonts.monaspace

    # CLI tools
    awscli2
    (google-cloud-sdk.withExtraComponents [
      google-cloud-sdk.components.gke-gcloud-auth-plugin
      google-cloud-sdk.components.kubectl
    ])
    ssm-session-manager-plugin
    bazelisk
    # bazelisk が同名の sha256sum を含むため、coreutils を優先する
    (lib.hiPrio coreutils)
    devenv
    difftastic
    fd
    findutils
    gh
    ghq
    gnused
    httpie
    jq
    k9s
    mycli
    ni
    tenv
    tflint
    peco
    pstree
    ripgrep
    tldr
    tree
    uv
    watch
    wget

    # Languages
    bun
    ghc
    cabal-install
    go
    nodejs
    ruby
    nixd
    nixfmt
    pnpm
  ];
  programs.home-manager.enable = true;

  # mycli
  home.file.".myclirc".source = ../../config/.myclirc;

  # ideavim
  home.file.".ideavimrc".source = ../../config/.ideavimrc;

  # starship
  programs.starship = {
    enable = true;
    enableBashIntegration = false;
    settings = {
      format = "$all\n$character";
      command_timeout = 1000;

      line_break = {
        # format で明示的に改行をいれてるので、disabled にする
        disabled = true;
      };

      character = {
        success_symbol = "[\\$](bold green)";
        error_symbol = "[\\$](bold red)";
        # zsh ではこれだけしか使えない
        vimcmd_symbol = "[V](bold green)";
      };

      aws.disabled = true;
      gcloud.disabled = true;
      package.disabled = true;
      username.disabled = true;
      time.disabled = true;
      jobs.disabled = false;
    };
  };

  # fzf
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    enableBashIntegration = true;
    tmux.enableShellIntegration = true;
    defaultCommand = "fd --type f --hidden --follow --exclude .git";
    defaultOptions = [ "--height=40%" "--layout=reverse" "--border" ];
  };

  # direnv
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    config.global.hide_env_diff = true;
  };
}
