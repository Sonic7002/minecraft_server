
#!/usr/bin/env bash

set -euo pipefail

echo "Setting up Minecraft server environment..."

# Install dependencies
apt update
apt install -y curl openjdk-21-jre-headless
apt install -y tmux

# Download Minecraft server
echo "Downloading Minecraft server..."
curl -fL --retry 3 -o server.jar \
https://piston-data.mojang.com/v1/objects/64bb6d763bed0a9f1d632ec347938594144943ed/server.jar

# Install Playit
echo "Installing localtonet agent..."
curl -fsSL https://localtonet.com/install.sh | sh

# Install Python dependencies
apt install -y python3 python3-venv python3-pip

# Create virtual environment
python3 -m venv .venv

# Install requirements inside venv
.venv/bin/python -m pip install --upgrade pip
.venv/bin/python -m pip install -r requirements.txt

echo "Fetching latest world"

java -version
python3 --version

.venv/bin/python download.py

echo "Environment setup complete!"