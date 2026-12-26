{ pkgs, ... }:
let
  wrapper = pkgs.writeShellScript "cached-rustc" ''
    if [ "''${CARGO_INCREMENTAL:-}" = 1 ]; then
      exec "$@"
    fi
    exec ${pkgs.sccache}/bin/sccache "$@"
  '';
in
{
  home.packages = [ pkgs.sccache ];
  home.file."Library/Application Support/Mozilla.sccache/config".text = ''
    [cache.disk]
    size = ${toString (15 * 1024 * 1024 * 1024)}
  '';

  home.file.".cargo/config.toml".text = ''
    [build]
    incremental = false
    rustc-wrapper = "${wrapper}"

    [profile.dev]
    debug = "line-tables-only"
  '';

  launchd.agents.rust-cache-cleanup = {
    enable = true;
    config = {
      Label = "org.nix-community.home.rust-cache-cleanup";
      ProgramArguments = [
        "${pkgs.python3}/bin/python3"
        "${./rust-cache-cleanup.py}"
      ];
      StartCalendarInterval = [
        {
          Hour = 4;
          Minute = 15;
        }
      ];
      ProcessType = "Background";
      LowPriorityIO = true;
    };
  };
}
