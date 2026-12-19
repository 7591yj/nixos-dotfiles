{
  lib,
  pkgs,
  ...
}:
let
  requestedPackages = with pkgs; [
    # productivity
    (callPackage ../../../pkgs/astra.nix { })
    (callPackage ../../../pkgs/pen.nix { })

    # viewer
    iina
    readest

    # file management
    localsend
    sshfs

    # graphics
    imagemagick

    # security
    proton-pass

    # utils
    diffutils
    duf
    ffmpeg
    file
    p7zip
    pv
    unrar
  ];
in
{
  environment.systemPackages = builtins.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform) requestedPackages;

  system.activationScripts.postActivation.text = lib.mkAfter ''
    if [ "$(launchctl managername)" = "Aqua" ]; then
      echo "refreshing LaunchServices app registrations..." >&2
      lsregister="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

      if [ -x "$lsregister" ]; then
        "$lsregister" -r -domain local -domain system -domain user >/dev/null 2>&1 || true
      fi
    fi
  '';

  homebrew = {
    enable = true;
    taps = [
      "barutsrb/tap"
    ];
    brews = [ "mole" ];
    casks = [
      "affinity"
      "anki"
      "chatgpt"
      "element"
      "ghostty"
      "jellyfin-media-player"
      "macfuse"
      "discord"
      "makemkv"
      "musicbrainz-picard"
      "omniwm"
      "onlyoffice"
      "orbstack"
      "proton-drive"
      "raycast"
      "steam"
      "tailscale-app"
      "telegram"
      "slack"
      "zed"
    ];
  };
}
