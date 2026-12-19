{ config, ... }:
let
  u = config.mySystem.username;
  h = "/home/${u}";
  repo = "${h}/nixos-dotfiles";
in
{
  systemd.tmpfiles.rules = [
    # Keep Noctalia base config repo-backed; GUI edits go to ~/.local/state/noctalia/settings.toml.
    "d  ${h}/.config/noctalia 0755 ${u} users -"
    "L+ ${h}/.config/noctalia/config.toml - - - - ${repo}/dotfiles/noctalia/config.toml"
    "L+ ${h}/.config/noctalia/palettes    - - - - ${repo}/dotfiles/noctalia/palettes"

    "d  ${h}/.config/ghostty 0755 ${u} users -"
    "L+ ${h}/.config/ghostty/config.ghostty   - - - - ${repo}/dotfiles/ghostty/config.ghostty"
    "L+ ${h}/.config/ghostty/platform.ghostty - - - - ${repo}/dotfiles/ghostty/platform.nixos.ghostty"
    "L+ ${h}/.config/zed               - - - - ${repo}/dotfiles/zed"

    # Keep static Umbriel config files repo-backed while leaving ~/.config/umbriel
    # writable so Noctalia's Umbriel template can write ~/.config/umbriel/noctalia.toml.
    "d  ${h}/.config/umbriel 0755 ${u} users -"
    "L+ ${h}/.config/umbriel/config.toml      - - - - ${repo}/dotfiles/umbriel/config.toml"
    "L+ ${h}/.config/umbriel/binds.toml       - - - - ${repo}/dotfiles/umbriel/binds.toml"
    "L+ ${h}/.config/umbriel/outputs.toml     - - - - ${repo}/dotfiles/umbriel/outputs.toml"
    "L+ ${h}/.config/umbriel/windowrules.toml - - - - ${repo}/dotfiles/umbriel/windowrules.toml"

    # Tauon theme
    "d  ${h}/.local/share/TauonMusicBox/theme 0755 ${u} users -"
    "L+ ${h}/.local/share/TauonMusicBox/theme/tomorrow-night.ttheme - - - - ${repo}/dotfiles/tauon/tomorrow-night.ttheme"
  ];
}
