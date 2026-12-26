{ config, pkgs, ... }:
{
  sops.secrets.icon = {
    format = "binary";
    sopsFile = ../../secrets/icon.png;
    owner = config.mySystem.username;
  };

  mySystem.fastfetch.logoPath = config.sops.secrets.icon.path;

  home-manager.users.${config.mySystem.username} = {
    home.packages = [ pkgs.rclone ];

    programs.agent-skills = {
      sources.cypress.path = ./skills;
      skills.enable = [ "run-on-aspen" ];
    };

    home.file.".ssh/config.d/aspen-lap-lavie.conf".text = ''
      Host aspen-lap-lavie
        ControlMaster auto
        ControlPersist 10m
        ControlPath ~/.ssh/cm-%C
    '';
  };
}
