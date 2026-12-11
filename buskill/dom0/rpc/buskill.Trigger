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
soft-shutdown) sudo shutdown -h now ;;
hard-reboot) sudo bash -c "echo b > /proc/sysrq-trigger" ;;
self-destruct) sudo /usr/bin/buskill-selfdestruct --yes ;;
*) /usr/bin/buskill-lock-screens ;;
esac
