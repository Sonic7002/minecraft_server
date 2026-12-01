#!/usr/bin/env bash

SESSION="minecraft"

if tmux has-session -t "$SESSION" 2>/dev/null; then
    echo "Stopping Minecraft server..."
    tmux send-keys -t "$SESSION" "stop" Enter

    # Wait for server process to exit
    while tmux has-session -t "$SESSION" 2>/dev/null; do
        sleep 2
    done

    echo "Minecraft server stopped."
else
    echo "Minecraft server is not running."
fi

echo "Creating backup"

source .venv/bin/activate
python3 upload.py
deactivate
