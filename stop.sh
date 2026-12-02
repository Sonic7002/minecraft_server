
#!/usr/bin/env bash
set -euo pipefail

MINECRAFT_SESSION="minecraft"
TUNNEL_SESSION="tunnel"

# Stop Minecraft gracefully
if tmux has-session -t "$MINECRAFT_SESSION" 2>/dev/null; then
    echo "Stopping Minecraft server..."

    tmux send-keys -t "$MINECRAFT_SESSION" "stop" Enter

    # Wait for server process to exit
    while tmux has-session -t "$MINECRAFT_SESSION" 2>/dev/null; do
        sleep 2
    done

    echo "Minecraft server stopped."
else
    echo "Minecraft server is not running."
fi

# Stop Playit tunnel
if tmux has-session -t "$TUNNEL_SESSION" 2>/dev/null; then
    echo "Stopping Playit tunnel..."

    tmux kill-session -t "$TUNNEL_SESSION"

    echo "Playit tunnel stopped."
else
    echo "Playit tunnel is not running."
fi

# Create backup
echo "Creating backup..."

.venv/bin/python upload.py

echo "Shutdown and backup complete."
