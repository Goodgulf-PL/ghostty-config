# ghostty-config: fastfetch on start
if [[ -o interactive ]] && [[ "$TERM" = xterm-ghostty ]]; then
  command -v fastfetch >/dev/null && fastfetch
fi
