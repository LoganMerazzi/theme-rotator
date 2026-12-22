#!/bin/bash
# Removes the timer, hook, command and widget. Config, state and pinned themes stay.
systemctl --user disable --now theme-rotator.timer 2>/dev/null || true
rm -f ~/.config/systemd/user/theme-rotator.{service,timer} ~/.config/omarchy/hooks/post-boot.d/theme-rotator ~/.local/bin/theme-rotator
[[ -L ~/.config/omarchy/plugins/logan.theme-rotator ]] && rm ~/.config/omarchy/plugins/logan.theme-rotator
systemctl --user daemon-reload
echo "Removed. Config in ~/.config/theme-rotator and state in ~/.local/state/theme-rotator were kept."
