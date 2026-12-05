#!/usr/bin/env bash
set -e

NAME=minecraft-srv
IMAGE=docker.io/itzg/minecraft-server:latest
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVER_DIR="/mnt/data/minecraft-srv"

source "$SCRIPT_DIR/../core.sh"

prepare_dir "$SERVER_DIR"

stop_container

run_container \
    --userns=keep-id \
    --publish 25565:25565 \
    --tmpfs /tmp \
    --security-opt=no-new-privileges \
    --memory=6500m \
    --cpus=3 \
    --stop-timeout 60 \
    -e TZ="$TZ" \
    -e EULA=TRUE \
    -e SERVER_NAME="Knuspii Server" \
    -e MOTD="Knuspii Vanilla+ Server!" \
    -e MAX_PLAYERS=10 \
    -e VIEW_DISTANCE=10 \
    -e DIFFICULTY=normal \
    -e MODE=survival \
    -e TYPE=FABRIC \
    -e VERSION=1.20.1 \
    -e MEMORY=6G \
    -e OPS="$MC_OP" \
    -e ENABLE_WHITELIST=TRUE \
    -e WHITELIST="$MC_WHITELIST" \
    -e MODRINTH_PROJECTS="fabric-api,lithium,ferrite-core,modernfix,tree-harvester,dungeons-and-taverns,towns-and-towers,midnightlib,repurposed-structures-fabric,explorify,structory,ct-overhaul-village,moogs-voyager-structures,lukis-grand-capitals,ati-structures-vanilla-edition" \
    -e MODRINTH_DOWNLOAD_DEPENDENCIES=required \
    -v "$SERVER_DIR:/data" \
    "$IMAGE"

finish
