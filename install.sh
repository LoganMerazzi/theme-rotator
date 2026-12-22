#!/bin/bash
# Instala o theme-rotator: comando em ~/.local/bin, hook de boot e timer.
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p ~/.local/bin ~/.config/omarchy/hooks/post-boot.d
ln -sf "$DIR/theme-rotator" ~/.local/bin/theme-rotator
cat > ~/.config/omarchy/hooks/post-boot.d/theme-rotator <<HOOK
#!/bin/bash
# Troca o tema no boot (respeita on_boot do config). Roda em segundo plano.
"$HOME/.local/bin/theme-rotator" boot >/dev/null 2>&1 &
HOOK
chmod +x ~/.config/omarchy/hooks/post-boot.d/theme-rotator
# Widget da barra: link para a pasta plugin/ (editar o repositório vale direto na barra)
PLUGIN=~/.config/omarchy/plugins/logan.theme-rotator
mkdir -p ~/.config/omarchy/plugins
if [[ -e $PLUGIN && ! -L $PLUGIN ]]; then
  mv "$PLUGIN" "$PLUGIN.bak.$(date +%s)"
fi
ln -sfn "$DIR/plugin" "$PLUGIN"
if command -v omarchy >/dev/null; then
  omarchy bar put logan.theme-rotator --section right >/dev/null 2>&1 || true
fi

"$DIR/theme-rotator" config >/dev/null   # cria o config padrão se não existir
"$DIR/theme-rotator" enable
echo "Config: $("$DIR/theme-rotator" config)"
