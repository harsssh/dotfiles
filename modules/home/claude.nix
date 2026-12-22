{ config, lib, pkgs, ... }:
let
  # settings.json は Claude Code 自身が model・theme・autoMode 等の実行時状態を書き込む先なので、
  # ファイルごと Nix で配置すると CLI の書き込みと衝突する。ファイルは CLI に所有させ、
  # CLI の UI から変更しない値だけを activation でマージする。
  # マージは jq の * によるもので配列は置き換わるため、ここで宣言した配列は Nix が所有する。
  managedSettings = {
    statusLine = {
      type = "command";
      command = "~/.claude/statusline.sh";
    };
    # ユーザーが戻る必要があるとき (完了、エラーでの停止、確認待ち) に通知する。通知の内容は notify.sh がイベントごとに決める
    hooks =
      let
        notify = [
          {
            type = "command";
            command = "~/.claude/hooks/notify.sh";
          }
        ];
      in
      {
        Stop = [ { hooks = notify; } ];
        StopFailure = [ { hooks = notify; } ];
        # idle_prompt は Stop の通知と重なるので含めない
        Notification = [
          {
            matcher = "permission_prompt|elicitation_dialog|elicitation_url_dialog";
            hooks = notify;
          }
        ];
      };
    # Bash ツールのシェルを、ログインシェルの zsh ではなく bash にする。/bin/bash は 3.2 と古いので Nix の bash を使う
    env.CLAUDE_CODE_SHELL = lib.getExe pkgs.bashInteractive;
    autoCompactEnabled = false;
    autoMemoryEnabled = true;
    permissions.defaultMode = "auto";
    skipAutoPermissionPrompt = true;
    extraKnownMarketplaces.openai-codex.source = {
      source = "github";
      repo = "openai/codex-plugin-cc";
    };
    # オブジェクトは深くマージされ、書かなかったプラグインは CLI 側の値が残るので、使わないものは false を書く
    enabledPlugins = {
      # 変更のレビューを Codex に依頼する。codex CLI は Nix の外で入れている
      "codex@openai-codex" = true;
      "skill-creator@claude-plugins-official" = true;
      "slack@claude-plugins-official" = true;
      "typescript-lsp@claude-plugins-official" = true;
      "ruby-lsp@claude-plugins-official" = true;
      "gopls-lsp@claude-plugins-official" = true;
      "aws-core@claude-plugins-official" = true;
      # 組み込みの /code-review スキルと役割が重なる
      "code-review@claude-plugins-official" = false;
      "context7@claude-plugins-official" = false;
      "github@claude-plugins-official" = false;
      # claude.ai のアカウントから同期されるもの。上とは別のプラグインとして読み込まれる
      "github@synced" = false;
      "frontend-design@claude-plugins-official" = false;
      "serena@claude-plugins-official" = false;
      "lua-lsp@claude-plugins-official" = false;
      # commit-push-pr, clean_gone がブランチ運用や PR 作成のルールと合わず、commit は無くても困らない
      "commit-commands@claude-plugins-official" = false;
    };
    # aws-core はスキルだけを使う。プラグインを無効にせず、同梱の MCP サーバーだけを止める
    deniedMcpServers = [ { serverName = "plugin:aws-core:aws-mcp"; } ];
    permissions.deny = [
      # 取り消せない、または影響の大きい GitHub の操作をさせない
      "mcp__github__delete_repository"
      "mcp__github__merge_pull_request"
      "mcp__github__delete_file"
      # 利用者の名前で、他人に見えるコメント・レビューの投稿や Copilot の起動をさせない
      "mcp__github__add_issue_comment"
      "mcp__github__add_comment_to_pending_review"
      "mcp__github__pull_request_review_write"
      "mcp__github__add_reply_to_pull_request_comment"
      "mcp__github__update_issue_comment"
      "mcp__github__request_copilot_review"
      "mcp__github__assign_copilot_to_issue"
      "mcp__github__create_pull_request_with_copilot"
      # HCP Terraform の状態を変える操作をさせない。get_sentinel_mock は名前に反して plan export を作る
      "mcp__terraform__create_run"
      "mcp__terraform__create_workspace"
      "mcp__terraform__create_no_code_workspace"
      "mcp__terraform__update_workspace"
      "mcp__terraform__create_workspace_tags"
      "mcp__terraform__create_workspace_variable"
      "mcp__terraform__update_workspace_variable"
      "mcp__terraform__create_variable_set"
      "mcp__terraform__create_variable_in_variable_set"
      "mcp__terraform__delete_variable_in_variable_set"
      "mcp__terraform__attach_variable_set_to_workspaces"
      "mcp__terraform__detach_variable_set_from_workspaces"
      "mcp__terraform__attach_policy_set_to_workspaces"
      "mcp__terraform__get_sentinel_mock"
    ];
  };
  managedSettingsFile = (pkgs.formats.json { }).generate "claude-managed-settings.json" managedSettings;
in
{
  # skills/ をディレクトリごとリンクすると ~/.claude/skills 自体がシンボリックリンクになり、
  # ローカル限定スキルを追加できない。スキル単位でリンクすることで実ディレクトリにする。
  # 同一モジュール内で home.file."key" と home.file = の混在は衝突するため、一括で定義する。
  home.file = {
    ".claude/CLAUDE.md".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/claude/CLAUDE.md";
    ".claude/statusline.sh" = {
      source = ../../config/claude/statusline.sh;
      executable = true;
    };
    ".claude/hooks/notify.sh" = {
      source = ../../config/claude/hooks/notify.sh;
      executable = true;
    };
  } // builtins.listToAttrs (
    map (name: {
      name = ".claude/skills/${name}";
      value.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/claude/skills/${name}";
    }) (
      builtins.attrNames (
        lib.filterAttrs (_: type: type == "directory") (builtins.readDir ../../config/claude/skills)
      )
    )
  );

  # imozuru skill のスクリプトが使う。macOS の /usr/bin/python3 は 3.9 で、スクリプトが求める 3.10 に届かない
  home.packages = [
    pkgs.python3
    pkgs.poppler-utils
    # OCR は英語だけを使うので、全言語のデータを入れない
    (pkgs.tesseract.override { enableLanguages = [ "eng" ]; })
    pkgs.yt-dlp
  ];

  home.activation.mergeClaudeSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    settings="${config.home.homeDirectory}/.claude/settings.json"
    if [ -e "$settings" ]; then src="$settings"; else src=/dev/null; fi
    tmp=$(mktemp "$settings.XXXXXX")
    # 壊れた JSON を上書きすると CLI が書いた設定を失うので、マージできなければ何もしない
    if ${lib.getExe pkgs.jq} -n --slurpfile managed ${managedSettingsFile} \
        '(first(inputs) // {}) * $managed[0]' "$src" > "$tmp"; then
      if ! cmp -s "$tmp" "$settings"; then
        run mv "$tmp" "$settings"
      fi
    else
      warnEcho "$settings is not valid JSON; skipped merging Nix-managed Claude Code settings"
    fi
    rm -f "$tmp"
  '';
}
