#!/bin/bash
# Remove timer, hook e comando. Temas baixados e o config ficam.
systemctl --user disable --now theme-rotator.timer 2>/dev/null || true
rm -f ~/.config/systemd/user/theme-rotator.{service,timer} ~/.config/omarchy/hooks/post-boot.d/theme-rotator ~/.local/bin/theme-rotator
[[ -L ~/.config/omarchy/plugins/logan.theme-rotator ]] && rm ~/.config/omarchy/plugins/logan.theme-rotator
systemctl --user daemon-reload
echo "Removido. Config em ~/.config/theme-rotator e estado em ~/.local/state/theme-rotator foram mantidos."
