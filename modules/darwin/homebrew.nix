{ config, ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      cleanup = "zap";
      extraFlags = [ "--quiet" ];
    };
    taps = [ "stablyai/orca" ];
    brews = [
      "newrelic-cli"
      "render"
    ];
    casks = [
      "1password"
      "1password-cli"
      "arc"
      "google-japanese-ime"
      "jetbrains-toolbox"
      "karabiner-elements"
      "obsidian"
      "raycast"
      "slack"
      "stablyai/orca/orca"
      "tailscale-app"
      "zen"
    ];
    masApps = {
      RunCat = 1429033973;
      "Okta Verify" = 490179405;
      Kindle = 302584613;
    };
  };

  environment.systemPath = [ "${config.homebrew.prefix}/bin" ];
}
