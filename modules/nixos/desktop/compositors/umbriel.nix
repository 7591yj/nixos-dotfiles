{
  config,
  lib,
  pkgs,
  ...
}:
let
  fullscreenIdleInhibit = pkgs.writeShellApplication {
    name = "umbriel-fullscreen-idle-inhibit";
    runtimeInputs = [
      config.programs.umbriel.package
      pkgs.coreutils
      pkgs.jq
      pkgs.systemd
    ];
    text = ''
      inhibit_pid=""

      release_inhibit() {
        if [ -n "$inhibit_pid" ]; then
          kill "$inhibit_pid" 2>/dev/null || true
          wait "$inhibit_pid" 2>/dev/null || true
          inhibit_pid=""
        fi
      }

      trap release_inhibit EXIT INT TERM

      while IFS= read -r line; do
        if printf '%s\n' "$line" | jq -e 'any(.data[]?; .active == true and .fullscreen == true)' >/dev/null 2>&1; then
          if [ -z "$inhibit_pid" ] || ! kill -0 "$inhibit_pid" 2>/dev/null; then
            systemd-inhibit \
              --what=idle \
              --who=umbriel-fullscreen \
              --why="Focused window is fullscreen" \
              --mode=block \
              sleep infinity >/dev/null 2>&1 &
            inhibit_pid=$!
          fi
        else
          release_inhibit
        fi
      done < <(umbriel subscribe windows)
    '';
  };
in
lib.mkIf (config.mySystem.desktop.compositor == "umbriel") {
  programs.umbriel.enable = true;

  systemd.user.services.umbriel-fullscreen-idle-inhibit = {
    description = "Inhibit idle while a fullscreen window is focused in Umbriel";
    partOf = [ "umbriel-session.target" ];
    after = [ "umbriel-session.target" ];
    wantedBy = [ "umbriel-session.target" ];

    serviceConfig = {
      ExecStart = lib.getExe fullscreenIdleInhibit;
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
