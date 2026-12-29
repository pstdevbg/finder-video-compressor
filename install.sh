#!/bin/bash
# Installs the Finder Quick Actions for the current user. No sudo needed.
#   ./install.sh            Compress to 5mb, 10mb and 20mb
#   ./install.sh 8 25 50    your own sizes (replaces the ones installed before)
set -euo pipefail

REPO=pstdevbg/finder-video-compressor
BIN="$HOME/.local/bin"
SERVICES="$HOME/Library/Services"
PBS=/System/Library/CoreServices/pbs
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

die() { echo "error: $*" >&2; exit 1; }

main() {
  [ "$(uname)" = Darwin ] || die "this only works on macOS"
  [ $# -gt 0 ] || set -- 5 10 20
  local mb wf src tmp=""
  for mb in "$@"; do
    [[ $mb =~ ^[1-9][0-9]*$ ]] || die "sizes must be whole megabytes, got: $mb"
  done

  if ! command -v ffmpeg >/dev/null; then
    command -v brew >/dev/null || die "ffmpeg is missing. Install Homebrew (https://brew.sh), then run: brew install ffmpeg"
    echo "Installing ffmpeg with Homebrew..."
    brew install ffmpeg </dev/null
  fi
  ffmpeg -version >/dev/null 2>&1 || die "ffmpeg is installed but won't start. Try: brew upgrade ffmpeg"
  local encoders; encoders=$(ffmpeg -hide_banner -encoders 2>/dev/null)
  [[ $encoders == *libsvtav1* ]] || die "this ffmpeg has no libsvtav1 encoder. Try: brew install ffmpeg"

  # Use the files next to this script, or download them when piped from curl.
  src=$(cd "$(dirname "$SELF")" 2>/dev/null && pwd || true)
  if [ -z "$SELF" ] || [ ! -f "$src/bin/compress-to-mb" ]; then
    tmp=$(mktemp -d)
    trap "rm -rf '$tmp'" EXIT
    curl -fsSL "https://github.com/$REPO/archive/refs/heads/main.tar.gz" | tar -xz -C "$tmp" --strip-components 1
    src=$tmp
  fi

  # Never overwrite somebody else's Quick Action of the same name.
  for mb in "$@"; do
    wf="$SERVICES/Compress to $mb""mb.workflow"
    if [ -e "$wf" ] && ! grep -qs compress-to-mb "$wf/Contents/document.wflow"; then
      die "$wf already exists and isn't ours. Move it away first."
    fi
  done
  for wf in "$SERVICES"/Compress\ to\ *mb.workflow; do
    if grep -qs compress-to-mb "$wf/Contents/document.wflow"; then rm -r "$wf"; fi
  done

  mkdir -p "$BIN" "$SERVICES"
  install -m 755 "$src/bin/compress-to-mb" "$BIN/compress-to-mb"
  for mb in "$@"; do
    wf="$SERVICES/Compress to $mb""mb.workflow/Contents"
    mkdir -p "$wf"
    sed "s/__MB__/$mb/g" "$src/workflow/Info.plist" > "$wf/Info.plist"
    sed -e "s/__MB__/$mb/g" -e "s/__UUID1__/$(uuidgen)/" -e "s/__UUID2__/$(uuidgen)/" -e "s/__UUID3__/$(uuidgen)/" \
      "$src/workflow/document.wflow" > "$wf/document.wflow"
    echo "Installed: Compress to $mb""mb"
  done
  "$PBS" -update || true
  echo "Done. Right-click a video in Finder and look under Quick Actions or Services."
}

SELF="${BASH_SOURCE[0]:-}"
main "$@"
