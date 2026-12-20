{
  # launchd の maxfiles の soft limit は既定で 256 で、sudo の中ではこの値に戻る。
  # sudo darwin-rebuild switch が flake の評価中に Too many open files で失敗するため、起動時に引き上げる
  launchd.daemons.limit-maxfiles.serviceConfig = {
    ProgramArguments = [
      "/bin/launchctl"
      "limit"
      "maxfiles"
      "65536"
      "unlimited"
    ];
    RunAtLoad = true;
  };
}
