# tty2 is the second desktop: log in there (Ctrl+Alt+F2) while another user's
# niri session stays on tty1 (greetd), then switch with Ctrl+Alt+F1 / F2.
# Other ttys stay plain text consoles for rescue work.
# Only the interactive login shell: niri-session itself re-execs "$SHELL -l -c"
# (non-interactive), which would otherwise exec niri-session again forever.
if [[ -o interactive ]] && [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 2 ]; then
  exec niri-session
fi
