#!/bin/bash

set -e

# Load environment variables
set -a
source .env
set +a

# Validate token
if [[ -z "$LOCALTOKEN" ]]; then
    echo "Error: LOCALTOKEN is missing"
    exit 1
fi

# Start Localtonet
localtonet --authtoken "$LOCALTOKEN"