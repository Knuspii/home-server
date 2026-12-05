#!/usr/bin/env bash
# Script to tidy up my fu***** server
# Run via cron:
# 0 1 * * * bash /srv/daily_janitor.sh

set -Eeu

PODMAN_USER="user"
MOUNT="/mnt/data"
source /srv/podman/.env
date

# ROOT-CHECK
if [ "${EUID}" -ne 0 ]; then
    echo "Please run this as root."
    exit 1
fi

tidy_up() {
    # Mount
    find ${MOUNT} ! -user user -exec chown user:user {} +
    find ${MOUNT} -type f ! -perm 600 -exec chmod 600 {} +
    find ${MOUNT} -type d ! -perm 700 -exec chmod 700 {} +
    # Other logs
    for f in /srv/logs/*; do
        [ -f "$f" ] || continue
        tmp=$(mktemp)
        tail -n 1000 "$f" > "$tmp" && cat "$tmp" > "$f"
        rm -f "$tmp"
    done
    echo "[OK] Tidy up"
}

weekstart() {
    # On mondays only
    if [[ "$(date +%w)" == "1" ]]; then
        find ${MOUNT}/Temp -mindepth 1 -delete || true
        bash /srv/utils/vikunja_cleanup.sh
        sudo -iu "$PODMAN_USER" podman restart minecraft-srv playit
    else
        echo "Not monday skipping..."
    fi
}

basic_cleanup() {
    apt-get clean >/dev/null
    sudo -iu "$PODMAN_USER" podman system prune -a -f >/dev/null
    journalctl --vacuum-time=30d >/dev/null
    find /tmp /var/tmp -mindepth 1 -mtime +30 -delete 2>/dev/null || true
    echo "[OK] Cleanup"
}

tidy_up
basic_cleanup
weekstart
curl -fsS -m 10 --retry 3 ${KUMA_JANITOR}?status=up
