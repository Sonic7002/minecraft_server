#!/usr/bin/env bash

set -euo pipefail
cd "$(dirname "$0")"

SESSION="minecraft"

if tmux has-session -t "$SESSION" 2>/dev/null; then
    echo "Minecraft server is already running."
    exit 1
fi

tmux new-session -d -s "$SESSION" \
    "bash -c './start.sh; echo; echo \"Server exited with code \$?. Press Enter to close.\"; read'"

set -a
source .env
set +a

./start_playit.sh
echo "Minecraft session created."