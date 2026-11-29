#!/bin/bash
# Sets up the media-studio repo and the video folders on the NAS share.
# Run INSIDE the container as node:
#   bash /workspace/nas-ai-controller/setup/init-media-studio.sh
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="${1:-/workspace/media-studio}"
VID="${VIDEOS_DIR:-/videos}"

# 1. Finished videos on the NAS share (not in git)
if [ -d "$VID" ] && [ -w "$VID" ]; then
  mkdir -p "$VID/_inbox"
  for ch in working-model story-studio; do
    mkdir -p "$VID/$ch/01-drafts" "$VID/$ch/02-ready" "$VID/$ch/03-uploaded"
  done
  echo "Video folders ready in $VID"
else
  echo "WARNING: $VID is missing or not writable."
  echo "Create the YouTube share, redeploy the compose file, then run this again."
fi

# 2. Repo structure (source only)
cd "$REPO"
mkdir -p channels/working-model/brand channels/working-model/series \
         channels/story-studio/brand channels/story-studio/series tools
for d in channels/working-model/brand channels/working-model/series \
         channels/story-studio/brand channels/story-studio/series; do
  if [ -z "$(ls -A "$d")" ]; then touch "$d/.gitkeep"; fi
done
cp "$HERE/CLAUDE.md" ./CLAUDE.md
cp "$HERE/gitignore" ./.gitignore
cp "$HERE/upload-template.md" ./tools/upload-template.md

# 3. Commit and push
git checkout -B main 2>/dev/null || true
git add -A
git commit -m "Set up media studio structure" || echo "Nothing new to commit"
git push -u origin main
echo "media-studio ready at $REPO"
