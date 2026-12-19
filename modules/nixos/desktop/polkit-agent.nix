{ ... }:
{
  # Noctalia registers its own native Polkit authentication agent
  # ([shell] polkit_agent = true in dotfiles/noctalia/config.toml).
  security.polkit.enable = true;
}
