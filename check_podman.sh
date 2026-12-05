#!/usr/bin/env bash
# Check if podman containers are down
# Run via cron:
# */30 * * * * bash /srv/check_podman.sh

PODMAN_USER=user
source /srv/podman/.env
date

# Healthping
curl -m 10 --retry 5 https://knuspii.net/api/push/5e9BKwbCy2BzJPADGrQStThzwKwnIEEa?status=up

# Check running containers
FAILED=$(sudo -iu $PODMAN_USER podman ps -a --format "{{.Names}} {{.Status}}" | grep -v "Up" | awk '{print $1}')

if [ -z "$FAILED" ]; then
    echo "ALL UP!"
    curl -fsS -m 10 --retry 5 "${KUMA_PODMAN}?status=up&msg=ALL-UP"
else
    echo "DOWN! $FAILED"
    curl -fsS -m 10 --retry 5 "${KUMA_PODMAN}?status=down&msg=${FAILED}"
fi
