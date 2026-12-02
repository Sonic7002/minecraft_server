
#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

# Configuration
PLAYIT_BINARY="./playit-linux-amd64"
SOCKET_DIR="/tmp/playit"
SOCKET="$SOCKET_DIR/playitd.sock"

# Load environment variables
[[ -f .env ]] || {
    echo "Error: .env file not found."
    exit 1
}

set -a
source .env
set +a

# Validate secret
[[ -n "${PLAYIT_SECRET:-}" ]] || {
    echo "Error: PLAYIT_SECRET is missing."
    exit 1
}

# Check dependencies
command -v tmux >/dev/null || {
    echo "Error: tmux is not installed."
    exit 1
}

[[ -f "$PLAYIT_BINARY" ]] || {
    echo "Error: Playit binary not found."
    exit 1
}

# Prepare Playit
sudo chmod +x "$PLAYIT_BINARY"
mkdir -p "$SOCKET_DIR"

echo "Starting Playit tunnel..."

# Start Playit
exec "$PLAYIT_BINARY" \
    --secret "$PLAYIT_SECRET" \
    --socket-path "$SOCKET"
