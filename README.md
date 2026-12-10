# firefox-aizome

Firefox in the clothes of [Aizome](https://github.com/bitemyapp/sekka), the Sekka desktop: its
palette, its square corners, Archivo, and the focus rail along the top of the window.

![Firefox under Aizome: the amber tab, the rail, vertical tabs](docs/window.png)

Written against Firefox 162 (Nova) with vertical tabs. Horizontal tabs work too.

## Install

```sh
./install.sh                  # the default profile of the Firefox it finds
./install.sh --profile DIR    # or a profile you name
```

Then restart Firefox. The script copies three stylesheets and Archivo into the profile's `chrome/`
folder and writes a two-line `user.js` that turns `userChrome.css` on and asks pages for dark. It
copies rather than links because a Flatpak Firefox can't follow links out of its sandbox, so run it
again after any edit.

It leaves a `user.js` it didn't write alone and stops, and it keeps a `userChrome.css` that isn't
this theme as `userChrome.css.before-aizome`.

## The frame

Firefox decorates its own window, so Aizome gives it a tab and no frame. The theme draws the parts
of the frame that Firefox can reach.

![The rail with focus and without](docs/rail.png)

| Part | Where | Colour |
| --- | --- | --- |
| Rail | 2px along the top of the window | `focus` with focus; `tab_idle` under a 1px `bevel_hi` without |
| Toolbar edge | under the address bar, or the bookmarks bar when it shows | `bevel_lo` |
| Pipe | between the tabs and the sidebar's tools | `line` |

The rail is Aizome's own, colour for colour. The other two are picks: Aizome has no rule for them,
and each is one variable at the top of `chrome/userChrome.css` (`--ff-toolbar-edge`, `--ff-pipe`).

A window without focus changes its rail and nothing else, as Aizome's own windows do. Firefox would
fade the whole toolbar; the theme stops that.

## The palette

`chrome/aizome-palette.css` is the only file that names a colour. It is the `Palette` struct of
Aizome's `aizome-theme` crate, written out as custom properties:

```css
--az-surface: #1a1b26;    /* Palette::surface */
--az-bevel-hi: #ffffff12; /* Palette::bevel_hi */
--az-focus: #e0af68;      /* Palette::focus */
```

- One property per field, in the struct's order. An underscore becomes a hyphen.
- A colour is `#rrggbb` or `#rrggbbaa`, the form `Rgba::parse` reads.
- `--az-color-scheme` is the one line that isn't a field: `dark` or `light`, from
  `Palette::is_dark()`.

The file here is Night with the amber focus. To follow another theme or focus colour, write the
file again, whole, and restart Firefox; the stylesheets don't change. Anything that knows the
palette can do that, Aizome included.

The palette reaches Firefox's own windows and `about:` pages only. Web pages can't read it.

## Files

| File | What it is |
| --- | --- |
| `chrome/aizome-palette.css` | The colours |
| `chrome/userChrome.css` | Firefox's window: toolbars, tabs, sidebar, menus |
| `chrome/userContent.css` | New Tab and Home |
| `user.js` | The two preferences the theme needs |
| `install.sh` | Copies all of it into a profile |

## From a Nix flake

The repository is plain files, so a flake takes it as a source and runs the script:

```nix
inputs.firefox-aizome = { url = "github:animegolem/firefox-aizome"; flake = false; };
```

```nix
# NixOS: on every switch and login, for a Flatpak Firefox.
system.userActivationScripts.firefoxAizome.text = ''
  PATH=${lib.makeBinPath [ pkgs.coreutils pkgs.gnused pkgs.gnugrep pkgs.fontconfig ]}:$PATH \
    ${pkgs.bash}/bin/bash ${firefox-aizome}/install.sh || true
'';
```

## Licence

MIT. The colours are Aizome's, from [Sekka](https://github.com/bitemyapp/sekka).
