# shellcheck shell=bash

# Paths that should not be scanned as text. The staged scanner also receives
# binary-safe handling from git, but skipping known formats avoids noise.
should_scan_path() {
  local path=$1
  case "$path" in
    .git/*) return 1 ;;
    *.png|*.jpg|*.jpeg|*.gif|*.webp|*.ico) return 1 ;;
    *.pdf|*.zip|*.gz|*.tgz|*.bz2|*.xz) return 1 ;;
    *.woff|*.woff2|*.ttf|*.otf) return 1 ;;
  esac
  return 0
}
