number="${1:-1}"
image="$WALLPAPER_DIR/wp${number}.jpg"

if [ ! -f "$image" ]; then
  echo "Wallpaper not found: $image" >&2
  exit 1
fi

awww img "$image" --transition-type fade --transition-duration 0.5
