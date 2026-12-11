{% set usb_vms = salt['cmd.run_stdout']('qvm-ls --tags buskill --raw-list').split() %}
{% set guivm = salt['cmd.run']('qubes-prefs default_guivm') | trim %}
{% set dom0_user = salt['group.info']('qubes')['members'][0] %}

{% for usb_vm in usb_vms %}
buskill-unset-on-{{ usb_vm }}:
  cmd.run:
    - name: qvm-service --unset {{ usb_vm }} buskill

buskill-untag-{{ usb_vm }}:
  cmd.run:
    - name: qvm-tags {{ usb_vm }} del buskill
{% endfor %}

{% if guivm == 'dom0' %}
buskill-remove-xfce-shortcut:
  cmd.run:
    - name: |
        USER_UID=$(id -u {{ dom0_user }} 2>/dev/null)
        runuser -l {{ dom0_user }} -c "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/${USER_UID}/bus \
            xfconf-query --reset -c xfce4-keyboard-shortcuts \
            -p '/commands/custom/<Primary><Shift>f'" 2>/dev/null || true

buskill-remove-kde-shortcut:
  cmd.run:
    - name: |
        for kwriteconfig in kwriteconfig6 kwriteconfig5; do
            if command -v "${kwriteconfig}" >/dev/null 2>&1; then
                runuser -l {{ dom0_user }} -c "${kwriteconfig} --file kglobalshortcutsrc \
                    --group buskill-disarm.desktop \
                    --key _launch 'none,none,Disarm BusKill'" 2>/dev/null || true
                break
            fi
        done
{% else %}
buskill-remove-xfce-shortcut:
  cmd.run:
    - name: qvm-run --no-gui {{ guivm }} 'USER_UID=$(id -u) && DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/${USER_UID}/bus xfconf-query --reset -c xfce4-keyboard-shortcuts -p "/commands/custom/<Primary><Shift>f"' || true
{% endif %}
