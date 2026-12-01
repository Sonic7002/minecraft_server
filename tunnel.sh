
#!/usr/bin/env bash
set -euo pipefail

SESSION="tunnel"
PLAYIT_BIN="./playit-linux-amd64"
SOCKET="/tmp/playit/playitd.sock"

# Check dependencies
if ! command -v tmux >/dev/null 2>&1; then
    echo "Error: tmux is not installed."
    exit 1
fi

if [[ ! -f "$PLAYIT_BIN" ]]; then
    echo "Error: Playit binary not found."
    exit 1
fi

if [[ -z "${PLAYIT_SECRET:-}" ]]; then
    echo "Error: PLAYIT_SECRET environment variable is not set."
    exit 1
fi

# Create socket directory
mkdir -p /tmp/playit

# Avoid duplicate sessions
if tmux has-session -t "$SESSION" 2>/dev/null; then
    echo "Playit is already running in tmux session '$SESSION'."
    echo "Attach using: tmux attach -t $SESSION"
    exit 0
fi

# Start Playit in detached tmux session
tmux new-session -d -s "$SESSION" \
    "./playit-linux-amd64 --secret \"\$PLAYIT_SECRET\" --socket-path $SOCKET"

echo "Playit started in tmux session '$SESSION'."
echo "Attach: tmux attach -t $SESSION"
echo "Detach: Ctrl+B, then D"
