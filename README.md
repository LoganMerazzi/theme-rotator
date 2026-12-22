# theme-rotator

**English** · [Português (Brasil)](README.pt-BR.md)

Rotates your Omarchy theme on a timer and/or at every boot, using installed themes
or downloading themes from https://themes.omarchy.org filtered to your taste.

Requires Omarchy and Python 3.11+ (standard library only).

```bash
git clone https://github.com/LoganMerazzi/theme-rotator.git
cd theme-rotator
./install.sh                 # command in ~/.local/bin, boot hook, timer and bar widget
theme-rotator config         # config path (~/.config/theme-rotator/config.toml)
theme-rotator enable         # re-apply the interval after editing the config
```


| Command | What it does |
|---|---|
| `theme-rotator next` | switch now (`--local` / `--online` force the source) |
| `theme-rotator pin [theme]` | keep a downloaded theme (default: the current one) |
| `theme-rotator unpin [theme]` | make it temporary again |
| `theme-rotator list` | downloaded themes: pinned, temporary, removed |
| `theme-rotator search` | show online themes that pass the filters, without installing |
| `theme-rotator set <theme>` / `set --repo URL` | apply a specific theme |
| `theme-rotator status` | current theme, next switch, history (`--json` for scripts) |
| `theme-rotator disable` | turn the timer off |

## Bar widget

The `plugin/` folder is an Omarchy shell plugin (`logan.theme-rotator`), linked into
`~/.config/omarchy/plugins/` by `install.sh`.

- **Left click**: a card with the current theme, its origin (installed, temporary or pinned),
  the next switch, and the **Next**, **Download new** and **Pin/Unpin** buttons.
- **Right click**: switch theme right away.
- Follows switches made any way (timer, boot, theme switcher, notification button).

## How it works

- **Source**: on each switch, `download_chance` decides between an installed theme and a
  downloaded one. If one source has no candidates, the other is used.
- **Online filters** (`[online]`): the same as the website: mode, hue, nearby color, search
  and sort order.
- **Palette filters** (`[filters]`): read from each theme's `colors.toml`: mode, maximum text
  lightness (avoids harsh white), maximum background lightness, and warm palette.
- **Temporary themes**: a downloaded theme is removed when the next theme comes in, unless
  you pin it (`pin`, or the "Keep" button on the notification). Themes you installed
  yourself are never removed.
- **Reuse**: a theme is only skipped while it is among the last `avoid_recent` themes.
  A downloaded theme that was removed can be downloaded again; a pinned one joins the
  local rotation.

## Configuration

`~/.config/theme-rotator/config.toml` is created on first run:

```toml
language = "auto"        # "auto" (follows Omarchy), "en" or "pt-BR"
interval = "3h"          # "45m", "3h", "1d"; "0" turns timed switching off
on_boot = true           # also switch at every boot
download_chance = 50     # 0-100: chance of downloading instead of using an installed theme
avoid_recent = 5         # don't repeat any of the last N themes
notify = true

[local]
pool = ["all"]           # or a list of theme slugs
exclude = []
apply_filters = true     # apply [filters] to installed themes too

[online]
mode = "dark"                       # "dark", "light" or ""
hues = ["orange", "yellow", "red"]  # blue gray green orange pink purple red teal yellow
color = ""                          # hex like "#f2b52a", or "current" for the current accent
query = ""
sort = "stars"                      # "new", "stars" or "name"
max_pages = 4

[filters]
mode = "dark"
max_foreground_lightness = 92       # HSL 0-100; 100 = pure white
max_background_lightness = 25
warm = true                         # warm accent and cream-leaning text
```

## Language

Everything (command output, notifications, the default config's comments and the bar
widget) is available in English and Brazilian Portuguese. The command picks, in order:
the `THEME_ROTATOR_LANG` environment variable, `language` in the config, Omarchy's
language (Setup > Region > Language), then `LANG`. The widget follows Omarchy's language.

## Uninstall

```bash
./uninstall.sh   # removes the command, timer, hook and widget; keeps config, state and pinned themes
```

## License

MIT
