#!/bin/bash

set -euo pipefail

disarmed_until="$(cat /run/buskill/disarmed-until 2>/dev/null || true)"
case "${disarmed_until}" in
'' | *[!0-9]*) disarmed_until=0 ;;
esac

# The action is never chosen by the calling qube
if [ "$(date +%s)" -lt "${disarmed_until}" ]; then
    trigger=lock-screen
else
    trigger="$(qvm-features dom0 buskill-trigger 2>/dev/null || true)"
fi

case "${trigger}" in
soft-shutdown) action=(/usr/sbin/shutdown -h now) ;;
hard-reboot) action=(/usr/bin/bash -c "echo b > /proc/sysrq-trigger") ;;
self-destruct) action=(/usr/bin/buskill-selfdestruct --yes) ;;
*) action=(/usr/bin/buskill-lock-screens) ;;
esac

# Run once at a time and detached from the calling qube
exec sudo systemd-run --quiet --collect --unit=buskill-action -- "${action[@]}"
