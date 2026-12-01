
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
echo "Installing Playit agent..."

curl -O https://builds.playit.gg/2.1.0/playit-linux-amd64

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

# Configure GitHub Codespaces auto-start
echo "Configuring Codespaces startup..."

mkdir -p .devcontainer

cat > .devcontainer/devcontainer.json <<'EOF'
{
  "name": "Minecraft Server",
  "postStartCommand": "nohup bash -c 'cd /workspaces/minecraft_server && ./launch.sh' >/tmp/launch.log 2>&1 &"
}
EOF

chmod +x launch.sh

echo "Codespaces startup configured!"

echo "Environment setup complete!"