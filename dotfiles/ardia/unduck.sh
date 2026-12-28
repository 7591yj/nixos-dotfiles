set -eu

session="$HOME/Library/Application Support/com.ardia.browser/session.json"
url='https://unduck.link?q=%s'

is_default() {
  [[ -f "$session" ]] && jq -e --arg url "$url" '
    .settings | .searchEngine as $id |
    any(.customSearchEngines[]?; .id == $id and .url == $url)
  ' "$session" >/dev/null
}

if is_default; then
  exit 0
fi

engine=""
if [[ -f "$session" ]]; then
  engine=$(jq -r --arg url "$url" '
    .settings.customSearchEngines // [] |
    if any(.url == $url) then first(.[] | select(.url == $url) | .name)
    elif any(.keyword == "unduck" or .name == "Unduck") then error("Unduck name or shortcut already in use")
    else "" end
  ' "$session")
fi

/usr/bin/osascript "$1" "$engine" "$url"
for attempt in {1..20}; do
  if is_default; then
    exit 0
  fi
  sleep 0.25
done
echo "Ardia did not save Unduck as its default search engine." >&2
exit 1
