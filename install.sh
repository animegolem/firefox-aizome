#!/usr/bin/env bash
# Copy the Aizome theme into the Flatpak Firefox's active profile (titan).
# Copied, not stowed: the sandbox can't follow links into this repository.
# Run again after editing nix/hosts/titan/firefox/, then restart Firefox.
set -euo pipefail
src="$(cd "$(dirname "$0")/.." && pwd)/nix/hosts/titan/firefox"
base="$HOME/.var/app/org.mozilla.firefox/config/mozilla/firefox"
profile="$base/$(sed -n 's/^Default=//p' "$base/installs.ini" | head -1)"
[ -f "$profile/prefs.js" ] || { echo "No Firefox profile at $profile" >&2; exit 1; }
marker="// Aizome theme:"
if [ -f "$profile/user.js" ] && ! grep -qF "$marker" "$profile/user.js"; then
  echo "$profile/user.js is not ours; merge $src/user.js by hand" >&2; exit 1
fi
mkdir -p "$profile/chrome"
install -m 644 "$src/userChrome.css" "$src/userContent.css" "$profile/chrome/"
install -m 644 "$src/user.js" "$profile/user.js"
# Aizome's interface font, which the sandbox doesn't see otherwise.
font="$(fc-list | sed -n 's/^\([^:]*Archivo-VF\.ttf\):.*/\1/p' | head -1)"
[ -z "$font" ] || install -m 644 "$font" "$profile/chrome/Archivo-VF.ttf"
echo "Installed into $profile; restart Firefox."
