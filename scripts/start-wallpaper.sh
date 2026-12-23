if ! awww query >/dev/null 2>&1; then
  awww-daemon &
  daemon_pid=$!
fi

# The socket can exist before the Wayland output has appeared.
attempts=0
while :; do
  outputs="$(awww query 2>/dev/null)" && [ -n "$outputs" ] && break
  if [ -n "${daemon_pid:-}" ] && ! kill -0 "$daemon_pid" 2>/dev/null; then
    echo "awww-daemon exited before an output was available" >&2
    exit 1
  fi
  if [ "$attempts" -ge 100 ]; then
    echo "Timed out waiting for awww to advertise an output" >&2
    exit 1
  fi
  attempts=$((attempts + 1))
  sleep 0.1
done

set-wallpaper 1
