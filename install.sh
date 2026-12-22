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
  omarchy bar put logan.theme-rotator --section right >/dev/null 2>&1 || true
fi

"$DIR/theme-rotator" config >/dev/null   # creates the default config if missing
"$DIR/theme-rotator" enable
echo "Config: $("$DIR/theme-rotator" config)"
