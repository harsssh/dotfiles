{ ... }:
{
  # lazygit はファイル一覧から開くときに行番号を渡さないため、nvim 側で変更行を探す。
  # git.nix と plugins/snacks.nix の lazygit の設定から呼ばれる。
  programs.nixvim.userCommands.JumpToFirstChange = {
    desc = "HEAD から最初に変更された行を画面中央に表示する";
    command.__raw = ''
      function()
        -- 削除だけの hunk は直前の行番号を指し、ファイル先頭の削除では 0 になる
        local function first_changed_line(diff, line_count)
          local line = diff:match("\n@@ %-[%d,]+ %+(%d+)")
          return line and math.min(math.max(tonumber(line), 1), line_count)
        end

        local path = vim.api.nvim_buf_get_name(0)
        -- gitsigns の hunk は非同期に計算され、起動直後は使えないため git を直接呼ぶ
        local diff = vim.fn.system({
          "git", "-C", vim.fs.dirname(path),
          "diff", "--no-ext-diff", "--no-textconv", "--no-color", "--unified=0",
          "HEAD", "--", path,
        })
        if vim.v.shell_error ~= 0 then return end

        local line = first_changed_line(diff, vim.api.nvim_buf_line_count(0))
        if not line then return end
        vim.api.nvim_win_set_cursor(0, { line, 0 })
        vim.cmd("normal! zvzz")
      end
    '';
  };
}
