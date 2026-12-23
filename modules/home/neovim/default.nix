{ inputs, ... }:
{
  imports = [
    ./options.nix
    ./keymaps.nix
    ./autocmds.nix
    ./first-change.nix
    ./diagnostics.nix
    ./lsp.nix
    ./extra-packages.nix
    ./plugins
  ];

  programs.nixvim = {
    enable = true;
    # nixvim の nixpkgs は flake.nix の follows でこの flake のものに揃えている。
    # 明示しないと、nixvim が固定する版との不一致を警告される
    nixpkgs.source = inputs.nixpkgs;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    performance = {
      byteCompileLua = {
        enable = true;
        plugins = true;
      };
      # everforest と lualine が lua/lualine/themes/everforest.lua を、
      # snacks と nvim-treesitter が queries/markdown/injections.scm を
      # 同名で持つため、この 2 つは pack にまとめられない
      combinePlugins = {
        enable = true;
        standalonePlugins = [ "snacks.nvim" "everforest" ];
      };
    };

    luaLoader.enable = true;

    # Ruby provider は使っていない。有効だと nvim のラッパーが GEM_HOME を
    # 自身の gem 環境へ上書きし、LSP など子プロセスの gem 解決を壊す
    withRuby = false;

    colorschemes.everforest = {
      enable = true;
      settings = {
        background = "medium";  # "soft" | "medium" | "hard"
        ui_contrast = "high";
      };
    };
  };
}
