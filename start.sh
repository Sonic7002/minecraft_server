#!/usr/bin/env bash

set -e

cd "$(dirname "$0")"

# Configuration
SERVER_JAR="server.jar"
MIN_RAM="2G"
MAX_RAM="6G"

# Check Java
if ! command -v java &> /dev/null; then
    echo "Error: Java is not installed."
    exit 1
fi

# Check server JAR
if [ ! -f "$SERVER_JAR" ]; then
    echo "Error: $SERVER_JAR not found."
    exit 1
fi

sudo chown -R "$(whoami):$(whoami)" .

chmod -R u+rwX .

# Accept Minecraft EULA
echo "eula=true" > eula.txt

# Start server
exec java -Xms"$MIN_RAM" -Xmx"$MAX_RAM" \
    -jar "$SERVER_JAR" nogui --pidFile minecraft.pid