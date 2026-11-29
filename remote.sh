#!/bin/sh
# Run on the NAS over SSH. Starts Claude Code in Remote Control mode inside tmux,
# so you can drive it from the Claude app or claude.ai/code on any device.
# Usage: sudo sh remote.sh                      -> works in /workspace/media-studio
#        sudo sh remote.sh /workspace/other-repo
DIR="${1:-/workspace/media-studio}"
exec docker exec -it -u node claude-code \
  tmux new-session -A -s remote "cd '$DIR' && claude remote-control; bash"
