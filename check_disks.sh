#!/usr/bin/env bash
# Script to check my disks health and RAID
# Run via cron:
# 0 1 * * * bash /srv/check_disks.sh

set -Eeu

DISKS=("/dev/sda" "/dev/sdb" "/dev/sdc")
MOUNT="/mnt/data"
source /srv/podman/.env

check_disks() {
    local failed=0
    # SMART Health Check
    for disk in "${DISKS[@]}"; do
        if ! sudo smartctl -H "$disk" | grep -q "PASSED"; then
            echo "[ERROR] SMART Health FAILED: $disk"
            failed=1
        else
            echo "[OK] SMART Health: $disk"
        fi
    done

    # RAID / mdstat Check
    if [[ -r /proc/mdstat ]]; then
        if grep -qE '\[[U_]*_[U_]*\]' /proc/mdstat; then
            echo "[ERROR] RAID degraded"
            failed=1
        else
            echo "[OK] RAID status"
        fi
    else
        echo "[ERROR] Cannot read /proc/mdstat"
        failed=1
    fi

    # Mountpoint Check
    if mountpoint -q ${MOUNT}; then
        echo "[OK] ${MOUNT} mounted"
    else
        echo "[ERROR] ${MOUNT} not mounted"
        failed=1
    fi

    # Healthchecks ping
    if [[ $failed -eq 0 ]]; then
        curl -fsS -m 10 --retry 3 ${KUMA_DISKS}?status=up
        echo "[OK] Disks & RAID"
    else
        echo "[ERROR] Disk health check failed"
    fi
}

check_disks
