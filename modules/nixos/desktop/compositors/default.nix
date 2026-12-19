{
  lib,
  ...
}:
{
  imports = [
    ./umbriel.nix
  ];

  options.mySystem.desktop.compositor = lib.mkOption {
    type = lib.types.enum [ "umbriel" ];
    description = "Wayland compositor";
  };
}
