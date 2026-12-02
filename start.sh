
#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

# Configuration
SERVER_JAR="server.jar"
MIN_RAM="2G"
MAX_RAM="6G"

# Check dependencies
command -v java >/dev/null || {
    echo "Error: Java is not installed."
    exit 1
}

# Check server JAR
[[ -f "$SERVER_JAR" ]] || {
    echo "Error: $SERVER_JAR not found."
    exit 1
}

# Fix ownership and permissions
sudo chown -R "$(whoami):$(whoami)" .
chmod -R u+rwX .

# Accept Minecraft EULA
echo "eula=true" > eula.txt

echo "Starting Minecraft server..."

# Start server
exec java -Xms"$MIN_RAM" -Xmx"$MAX_RAM" \
    -jar "$SERVER_JAR" nogui --pidFile minecraft.pid
