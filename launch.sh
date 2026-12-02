#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

SESSION="minecraft"
SERVER_JAR="server.jar"
MIN_RAM="2G"
MAX_RAM="6G"

sudo chown -R "$(whoami):$(whoami)" .

echo "Starting Minecraft environment..."

# Check dependencies
command -v java >/dev/null || {
    echo "Error: Java is not installed."
    exit 1
}

command -v tmux >/dev/null || {
    echo "Error: tmux is not installed."
    exit 1
}

[[ -f "$SERVER_JAR" ]] || {
    echo "Error: $SERVER_JAR not found."
    exit 1
}

# Start Playit
echo "Starting Playit tunnel..."
./tunnel.sh

# Fix Minecraft world permissions if needed
if [[ -d world && ! -w world ]]; then
    echo "World directory is not writable. Fixing ownership..."

    sudo chown -R "$(id -un):$(id -gn)" world

    if [[ ! -w world ]]; then
        echo "Error: Unable to fix world permissions."
        exit 1
    fi

    echo "World ownership fixed."
fi

# Prevent duplicate Minecraft sessions
if tmux has-session -t "$SESSION" 2>/dev/null; then
    echo "Minecraft server is already running."
    echo "Attach: tmux attach -t $SESSION"
    exit 0
fi

# Start Minecraft
echo "Starting Minecraft server..."

tmux new-session -d -s "$SESSION" \
    "java -Xms$MIN_RAM -Xmx$MAX_RAM -jar $SERVER_JAR nogui"

echo "Minecraft session created."
echo
echo "Available sessions:"
tmux ls

echo
echo "Attach to Minecraft: tmux attach -t minecraft"
echo "Attach to Playit:    tmux attach -t tunnel"
