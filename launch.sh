
#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")"

SESSION="minecraft"

if tmux has-session -t "$SESSION" 2>/dev/null; then
    echo "Minecraft server is already running."
    exit 1
fi

tmux new-session -d -s "$SESSION" "./start.sh"

echo "Minecraft server launched in tmux."
