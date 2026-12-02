
#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

MINECRAFT_SESSION="minecraft"
TUNNEL_SESSION="tunnel"

# Check dependencies
command -v tmux >/dev/null || {
    echo "Error: tmux is not installed."
    exit 1
}

# Check scripts
for script in start.sh tunnel.sh; do
    [[ -f "$script" ]] || {
        echo "Error: $script not found."
        exit 1
    }
    chmod +x "$script"
done

# Start Minecraft
if tmux has-session -t "$MINECRAFT_SESSION" 2>/dev/null; then
    echo "Minecraft is already running."
else
    echo "Starting Minecraft..."
    tmux new-session -d -s "$MINECRAFT_SESSION" "./start.sh"
fi

# Start Playit
if tmux has-session -t "$TUNNEL_SESSION" 2>/dev/null; then
    echo "Playit tunnel is already running."
else
    echo "Starting Playit..."
    tmux new-session -d -s "$TUNNEL_SESSION" "./tunnel.sh"
fi

echo
echo "Startup complete."
echo
echo "Available sessions:"
tmux ls

echo
echo "Attach to Minecraft: tmux attach -t minecraft"
echo "Attach to Playit:    tmux attach -t tunnel"
