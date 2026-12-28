set -eu

prefs="$HOME/Library/Application Support/com.ardia.browser/Chromium/Default/Secure Preferences"
script=$1
ids=$2

installed() {
  [[ -f "$prefs" ]] && jq -e --argjson ids "$ids" '
    .extensions.settings as $settings | all($ids[]; $settings[.] != null)
  ' "$prefs" >/dev/null
}

if ! installed; then
  /usr/bin/open -g -a Ardia
  for attempt in {1..30}; do
    if installed; then break; fi
    sleep 1
  done
fi

pending=$(jq -r --argjson ids "$ids" '
  .extensions.settings as $settings |
  $ids[] | $settings[.] |
  select(.location == 6 and .disable_reasons == [8192]) |
  .manifest.name
' "$prefs")

if [[ -n "$pending" ]]; then
  names=()
  while IFS= read -r name; do
    names+=("$name")
  done <<< "$pending"
  /usr/bin/osascript "$script" "${names[@]}"
fi

if ! installed; then
  echo "Ardia has not downloaded all extensions. Quit Ardia and rebuild to retry." >&2
  exit 1
fi
