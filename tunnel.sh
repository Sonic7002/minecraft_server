#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

SESSION="tunnel"

# Load environment variables
if [[ ! -f .env ]]; then
    echo "Error: .env file not found."
    exit 1
fi

set -a
source .env
set +a

# Validate secret
if [[ -z "${PLAYIT_SECRET:-}" ]]; then
    echo "Error: PLAYIT_SECRET is missing."
    exit 1
fi

# Check dependencies
command -v tmux >/dev/null || {
    echo "Error: tmux is not installed."
    exit 1
}

[[ -f ./playit-linux-amd64 ]] || {
    echo "Error: Playit binary not found."
    exit 1
}

sudo chmod +x playit-linux-amd64
mkdir -p /tmp/playit

# Prevent duplicate sessions
if tmux has-session -t "$SESSION" 2>/dev/null; then
    echo "Playit is already running."
    exit 0
fi

# Start Playit in tmux
mkdir -p /tmp/playit

tmux new-session -d -s "$SESSION" \
  "bash -c 'set -a; source .env; set +a; ./playit-linux-amd64 --secret \"\$PLAYIT_SECRET\" --socket-path /tmp/playit/playitd.sock; code=\$?; echo; echo \"Playit exited with code \$code\"; exec bash -i'"

echo "Playit started in tmux session '$SESSION'."
echo "Attach: tmux attach -t $SESSION"
