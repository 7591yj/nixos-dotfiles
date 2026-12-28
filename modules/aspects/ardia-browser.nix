{ lib, ... }:
let
  inherit (import ../shared/chromium-extensions.nix) ids updateUrl;
  extensionIds = builtins.attrValues ids;
  oldPolicy = map (id: "${id};${updateUrl}") extensionIds;
in
{
  repo.aspects.ardia-browser = {
    platforms = [ "darwin" ];
    darwinModules = [
      ({ pkgs, ... }: {
        homebrew.taps = [ "ardia-browser/tap" ];
        homebrew.casks = [ "ardia-browser/tap/ardia" ];
        system.activationScripts.postActivation.text = lib.mkBefore ''
          ardiaPolicy="/Library/Managed Preferences/com.ardia.browser.plist"
          if [ -f "$ardiaPolicy" ] && /usr/bin/plutil -extract ExtensionInstallForcelist json -o - "$ardiaPolicy" 2>/dev/null |
            ${pkgs.jq}/bin/jq -e --argjson old ${lib.escapeShellArg (builtins.toJSON oldPolicy)} '. == $old' >/dev/null; then
            /usr/bin/plutil -remove ExtensionInstallForcelist "$ardiaPolicy"
          fi
        '';
      })
    ];
    homeModules = [
      (
        { lib, pkgs, ... }:
        let
          extensionsDir = "Library/Application Support/com.ardia.browser/Chromium/External Extensions";
          ensureExtensions = pkgs.writeShellScript "ardia-extensions" ''
            export PATH="${lib.makeBinPath [ pkgs.jq ]}:$PATH"
            ${builtins.readFile ../../dotfiles/ardia/extensions.sh}
          '';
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
          home.file = lib.genAttrs (map (id: "${extensionsDir}/${id}.json") extensionIds) (_: {
            text = builtins.toJSON { external_update_url = updateUrl; };
          });
          home.activation.ardiaExtensions = lib.hm.dag.entryAfter [ "ardiaUnduck" ] ''
            run ${ensureExtensions} ${../../dotfiles/ardia/extensions.applescript} ${lib.escapeShellArg (builtins.toJSON extensionIds)} || echo "Could not configure Ardia extensions." >&2
          '';
          xdg.configFile."ardia/config.json".source = ../../dotfiles/ardia/config.json;
          home.activation.ardiaUnduck = lib.hm.dag.entryAfter [ "ardiaTopApps" ] ''
            run ${ensureUnduck} ${../../dotfiles/ardia/unduck.applescript} || echo "Could not configure Unduck in Ardia." >&2
          '';
          home.activation.ardiaTopApps = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
            run ${ensureTopApps} || echo "Could not configure Ardia Top Apps." >&2
          '';
        }
      )
    ];
  };
}
