{ pkgs, ... }:
{
  programs.tmux = {
    enable = true;
    plugins = with pkgs.tmuxPlugins; [
      sensible
      resurrect
      yank
      vim-tmux-navigator
      prefix-highlight
    ];
    # continuum は読み込み時に status-right へ自動保存の処理を差し込み、@continuum-restore を読む。
    # plugins の run-shell は extraConfig より前に出力されるので、continuum だけ設定の後で読み込む
    extraConfig = builtins.readFile ../../config/tmux/.tmux.conf + ''
      run-shell ${pkgs.tmuxPlugins.continuum}/share/tmux-plugins/continuum/continuum.tmux
    '';
  };
}
