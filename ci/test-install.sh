#!/bin/bash

set -euxo pipefail

usbvm=sys-usb
repo="${CI_PROJECT_DIR:-$PWD}/artifacts/repository"

# Get the template behind the sys-usb disposable
template=$(qvm-prefs "$usbvm" template)
if [ "$(qvm-prefs "$template" klass)" != TemplateVM ]; then
    template=$(qvm-prefs "$template" template)
fi

# Install packages from build artifacts
find "$repo"/host-fc* -name 'qubes-buskill*.noarch.rpm' \
    -exec sudo dnf install -y {} \+
rpm=$(find "$repo"/vm-fc* -name 'qubes-buskill-vm-*.noarch.rpm' | head -1)
qvm-run -p -u root "$template" \
    'cat >/tmp/buskill.rpm && dnf install -y /tmp/buskill.rpm' <"$rpm"
qvm-shutdown --wait "$template"

sudo qubesctl --show-output state.apply buskill-dom0
[ "$(qvm-service "$usbvm" buskill)" = on ]
qvm-tags "$usbvm" list | grep -x buskill
[ "$(qvm-features dom0 buskill-trigger)" = lock-screen ]

sudo qubesctl --show-output --skip-dom0 --targets="$template" \
    state.apply buskill
qvm-run -p -u root "$template" 'rpm -q qubes-buskill-vm'

python3 -m qrexec.tools.qubes_policy_lint \
    /etc/qubes/policy.d/80-buskill.policy

if qvm-run -p "$template" 'qrexec-client-vm dom0 buskill.Trigger'; then
    echo "Error: buskill.Trigger allowed from '$template'"
    exit 1
fi
qvm-shutdown --wait "$template"

# Restart sys-usb with the udev rule
qvm-shutdown --wait "$usbvm"
qvm-start "$usbvm"
qvm-run -p "$usbvm" \
    'systemctl is-system-running --wait; systemctl is-active buskill.service'
qvm-run -p "$usbvm" 'test -L /etc/udev/rules.d/buskill.rules'

# Remove a USB host controller and check that dom0 got the trigger
start=$(date +%s)
qvm-run -p -u root "$usbvm" 'modprobe vhci-hcd && modprobe -r vhci-hcd'
triggered=
for _ in $(seq 30); do
    if sudo journalctl -u qubes-qrexec-policy-daemon --since "@$start" |
        grep -E "buskill\.Trigger\+?: $usbvm -> .*allowed" >/dev/null; then
        triggered=1
        break
    fi
    sleep 1
done
[ -n "$triggered" ]

# Check that the suspend hook disables the rule
qvm-run -p -u root "$usbvm" /etc/qubes/suspend-pre.d/buskill.sh
qvm-run -p "$usbvm" 'test ! -e /etc/udev/rules.d/buskill.rules'
sleep 10
start=$(date +%s)
qvm-run -p -u root "$usbvm" 'modprobe vhci-hcd && modprobe -r vhci-hcd'
sleep 10
if sudo journalctl -u qubes-qrexec-policy-daemon --since "@$start" |
    grep -E "buskill\.Trigger\+?: $usbvm -> " >/dev/null; then
    echo "Error: buskill.Trigger called while suspending"
    exit 1
fi
qvm-run -p -u root "$usbvm" /etc/qubes/suspend-post.d/buskill.sh
qvm-run -p "$usbvm" 'test -L /etc/udev/rules.d/buskill.rules'

buskill-disarm --quiet
[ "$(cat /run/buskill/disarmed-until)" -gt "$(date +%s)" ]

if buskill-set-trigger-to invalid; then
    echo "Error: invalid trigger accepted"
    exit 1
fi
buskill-set-trigger-to lock-screen

sudo qubesctl --show-output --skip-dom0 --targets="$template" \
    state.apply buskill-uninstall
sudo qubesctl --show-output state.apply buskill-dom0-uninstall
if qvm-tags "$usbvm" list | grep -x buskill; then
    echo "Error: tag 'buskill' still on '$usbvm'"
    exit 1
fi
if qvm-service "$usbvm" buskill; then
    echo "Error: service 'buskill' still set on '$usbvm'"
    exit 1
fi
if qvm-run -p -u root "$template" 'rpm -q qubes-buskill-vm'; then
    echo "Error: 'qubes-buskill-vm' still installed in '$template'"
    exit 1
fi
