{ ... }:
{
  repo.aspects.ardia-browser = {
    platforms = [ "darwin" ];
    darwinModules = [
      {
        homebrew.taps = [ "ardia-browser/tap" ];
        homebrew.casks = [ "ardia-browser/tap/ardia" ];
      }
    ];
    homeModules = [
      (
        { lib, pkgs, ... }:
        let
          inherit (import ../shared/chromium-extensions.nix) ids updateUrl;
          extensionsDir = "Library/Application Support/com.ardia.browser/Chromium/External Extensions";
          ensureUnduck = pkgs.writeShellScript "ardia-unduck" ''
            export PATH="${lib.makeBinPath [ pkgs.jq ]}:$PATH"
            ${builtins.readFile ../../dotfiles/ardia/unduck.sh}
          '';
          ensureTopApps = pkgs.writeShellScript "ardia-top-apps" ''
            set -eu
            session="$HOME/Library/Application Support/com.ardia.browser/session.json"
            missing=()
            for site in https://zutomayo.net/ https://mail.proton.me/; do
              pin=""
              if [[ -f "$session" ]]; then
                pin=$(${pkgs.jq}/bin/jq -r --arg site "$site" '
                  [.tabs[] | select(.profileId == "default" and .pin and ((.pinnedUrl // "") | startswith($site)))]
                  | if any(.pin.as == "tile") then "tile" else .[0].id // "" end
                ' "$session")
              fi
              if [[ "$pin" != tile ]]; then
                missing+=("$site" "$pin")
              fi
            done
            if (( ''${#missing[@]} )); then
              exec /usr/bin/osascript ${../../dotfiles/ardia/pin-tabs.applescript} "''${missing[@]}"
            fi
          '';
        in
        {
          home.file = lib.genAttrs (map (id: "${extensionsDir}/${id}.json") (builtins.attrValues ids)) (_: {
            text = builtins.toJSON { external_update_url = updateUrl; };
          });
          xdg.configFile."ardia/config.json".source = ../../dotfiles/ardia/config.json;
          home.activation.ardiaUnduck = lib.hm.dag.entryAfter [ "ardiaTopApps" ] ''
            run ${ensureUnduck} ${../../dotfiles/ardia/unduck.applescript} || echo "Could not configure Unduck in Ardia." >&2
          '';
          home.activation.ardiaTopApps = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
            run ${ensureTopApps} || echo "Could not configure Ardia Top Apps. Check macOS Automation and Accessibility permissions." >&2
          '';
        }
      )
    ];
  };
}
