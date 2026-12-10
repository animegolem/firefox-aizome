#!/usr/bin/env bash
# Install the Aizome theme into a Firefox profile, then restart Firefox.
#
#   ./install.sh                  the default profile of the Firefox found
#   ./install.sh --profile DIR    this profile
#
# The files are copied, not linked: a Flatpak Firefox can't follow links out
# of its sandbox. Run it again after editing the theme.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
profile=""
while [ $# -gt 0 ]; do
  case "$1" in
    --profile) profile="${2:?--profile needs a directory}"; shift 2 ;;
    -h|--help) sed -n '2,8s/^# \{0,1\}//p' "$0"; exit 0 ;;
    *) echo "install.sh: unknown argument: $1" >&2; exit 2 ;;
  esac
done

# Where Firefox keeps profiles: Flatpak, then the distribution's own, then Snap.
if [ -z "$profile" ]; then
  for base in \
    "$HOME/.var/app/org.mozilla.firefox/config/mozilla/firefox" \
    "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox" \
    "$HOME/.mozilla/firefox" \
    "$HOME/snap/firefox/common/.mozilla/firefox"; do
    [ -f "$base/installs.ini" ] || continue
    name="$(sed -n 's/^Default=//p' "$base/installs.ini" | head -1)"
    [ -n "$name" ] && [ -d "$base/$name" ] && { profile="$base/$name"; break; }
  done
fi
[ -n "$profile" ] || { echo "No Firefox profile found; pass --profile DIR" >&2; exit 1; }
[ -d "$profile" ] || { echo "No profile at $profile" >&2; exit 1; }

# user.js: ours carries a marker. Someone else's is left alone.
marker="// Aizome theme:"
if [ -f "$profile/user.js" ] && ! grep -qF "$marker" "$profile/user.js"; then
  echo "$profile/user.js is not ours; merge $here/user.js into it by hand" >&2; exit 1
fi

# A userChrome.css that isn't this theme is kept beside the new one.
mkdir -p "$profile/chrome"
for f in userChrome.css userContent.css; do
  old="$profile/chrome/$f"
  if [ -f "$old" ] && ! grep -q "Aizome" "$old"; then
    mv "$old" "$old.before-aizome"
    echo "Kept your $f as $f.before-aizome"
  fi
done

install -m 644 "$here"/chrome/*.css "$profile/chrome/"
install -m 644 "$here/user.js" "$profile/user.js"

# Aizome's interface font, beside the theme: a sandboxed Firefox doesn't see
# the system's fonts.
font="$(fc-list 2>/dev/null | sed -n 's/^\([^:]*Archivo-VF\.ttf\):.*/\1/p' | head -1)"
if [ -n "$font" ]; then
  install -m 644 "$font" "$profile/chrome/Archivo-VF.ttf"
elif [ ! -f "$profile/chrome/Archivo-VF.ttf" ]; then
  echo "Archivo isn't installed; the theme falls back to the system's sans" >&2
fi

echo "Installed into $profile; restart Firefox."
