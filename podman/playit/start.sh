#!/usr/bin/env bash
set -e

NAME=playit
IMAGE=ghcr.io/playit-cloud/playit-agent:latest
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/../core.sh"

stop_container

run_container \
    --read-only \
    --security-opt=no-new-privileges \
    -e TZ="$TZ" \
    -e SECRET_KEY="$PLAYIT_KEY" \
    "$IMAGE"

finish
