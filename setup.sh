
#!/usr/bin/env bash

set -euo pipefail

echo "Setting up Minecraft server environment..."

# Install dependencies
apt update
apt install -y curl openjdk-21-jre-headless

apt install -y python3
apt install -y python3-venv
apt install -y python3-pip

# Download Minecraft server
echo "Downloading Minecraft server..."
curl -fL --retry 3 -o server.jar \
https://piston-data.mojang.com/v1/objects/64bb6d763bed0a9f1d632ec347938594144943ed/server.jar

# Install Playit
echo "Installing Playit agent..."
curl -fsSL https://packages.playit.gg/install.sh | bash -s -- -y

python3 -m venv .venv

pip install -r requirements.txt

echo "Fetching latest world"

java -version
playit --version
python3  --version

source .venv/bin/activate
python3 download.py
deactivate

echo "Environment setup complete!"