#!/bin/sh
# Run this on the NAS over SSH to open (or reattach to) a Claude Code session.
# Usage: sh claude.sh            -> tmux session "main"
#        sh claude.sh game-dev   -> tmux session "game-dev"
SESSION="${1:-main}"
exec docker exec -it -u node claude-code tmux new-session -A -s "$SESSION"
