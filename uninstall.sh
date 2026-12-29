#!/bin/bash
# Removes the Quick Actions and the compress-to-mb command. Leaves ffmpeg alone.
set -euo pipefail
for wf in "$HOME/Library/Services"/Compress\ to\ *mb.workflow; do
  if grep -qs compress-to-mb "$wf/Contents/document.wflow"; then
    rm -r "$wf"
    echo "Removed: $(basename "$wf" .workflow)"
  fi
done
rm -f "$HOME/.local/bin/compress-to-mb"
/System/Library/CoreServices/pbs -update || true
echo "Done."
