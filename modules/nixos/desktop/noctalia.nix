{
  config,
  lib,
  pkgs,
  ...
}:
let
  greeterPkg = config.services.displayManager.noctalia-greeter.package;
  greeterExtraArgs = config.services.displayManager.noctalia-greeter.extraArgs;
in
{
  programs.noctalia = {
    enable = true;
    systemd = {
      enable = true;
      target = "${config.mySystem.desktop.compositor}-session.target";
    };
    recommendedServices.enable = true;
  };

  environment.systemPackages = [ pkgs.vicinae ];

  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordlessSyncUsers = [ config.mySystem.username ];
    cursorTheme = {
      package = pkgs.whitesur-cursors;
      name = "WhiteSur-cursors";
    };
    settings = {
      session.default = "Umbriel";
      user.default = config.mySystem.username;
      appearance = {
        theme_mode = "dark";
        font_family = "PlemolJP35 Console NF";
      };
      clock = {
        time_format = "{:%I:%M %p}";
      };
      cursor = {
        size = 29;
      };
      keyboard = {
        options = "altwin:swap_lalt_lwin";
        numlock = true;
      };
    };
  };

  # Ensure greetd exposes NixOS session desktop entries (e.g. Umbriel) to noctalia-greeter.
  services.greetd.settings.default_session.command =
    "${lib.getExe' pkgs.coreutils "env"} "
    + "XDG_DATA_DIRS=${config.services.displayManager.sessionData.desktops}/share:/run/current-system/sw/share "
    + "${lib.getExe' greeterPkg "noctalia-greeter-session"}"
    + lib.optionalString (greeterExtraArgs != [ ]) " ${lib.escapeShellArgs greeterExtraArgs}";
}
