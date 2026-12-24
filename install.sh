#!/bin/bash
# Installs theme-rotator: command in ~/.local/bin, boot hook, timer and bar widget.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p ~/.local/bin ~/.config/omarchy/hooks/post-boot.d
ln -sf "$DIR/theme-rotator" ~/.local/bin/theme-rotator
cat > ~/.config/omarchy/hooks/post-boot.d/theme-rotator <<HOOK
#!/bin/bash
# Switches theme at boot (honors on_boot in the config). Runs in the background.
"$HOME/.local/bin/theme-rotator" boot >/dev/null 2>&1 &
HOOK
chmod +x ~/.config/omarchy/hooks/post-boot.d/theme-rotator
# Bar widget: link to plugin/ (edits in the repository apply to the bar right away)
PLUGIN=~/.config/omarchy/plugins/logan.theme-rotator
mkdir -p ~/.config/omarchy/plugins
if [[ -e $PLUGIN && ! -L $PLUGIN ]]; then
  mv "$PLUGIN" "$PLUGIN.bak.$(date +%s)"
fi
ln -sfn "$DIR/plugin" "$PLUGIN"
if command -v omarchy >/dev/null; then
  # The shell only accepts a widget it has discovered, and discovery is asynchronous:
  # rescan, then retry for a few seconds.
  omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
  placed=0
  for _ in {1..20}; do
    if put_error=$(omarchy bar put logan.theme-rotator --section right 2>&1 >/dev/null); then
      placed=1
      break
    fi
    sleep 0.2
  done
  if (( ! placed )); then
    echo "Warning: could not add the bar widget: $put_error" >&2
    echo "Add it later with: omarchy plugin enable logan.theme-rotator --section right" >&2
  fi
fi

"$DIR/theme-rotator" config >/dev/null   # creates the default config if missing
"$DIR/theme-rotator" enable
echo "Config: $("$DIR/theme-rotator" config)"
