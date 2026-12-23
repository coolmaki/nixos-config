# Capture Cage and Quickshell diagnostics if the graphical greeter fails.
if systemd-cat -t quickshell-greeter cage -s -- qs -p "$QS_GREETER_CONFIG"; then
  exit 0
fi

echo "Graphical greeter failed; falling back to agreety" >&2
exec agreety --cmd "$QS_GREETER_UWSM start -e -D Hyprland hyprland.desktop"
