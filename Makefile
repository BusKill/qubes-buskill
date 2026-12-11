SYSLIBDIR ?= /lib
export SYSLIBDIR

install-dom0:
	install -m 644 -D buskill/dom0/buskill-disarm.desktop $(DESTDIR)/usr/share/applications/buskill-disarm.desktop
	install -m 644 -D buskill/dom0/i3/buskill.conf $(DESTDIR)/etc/i3/config.d/buskill.conf
	install -m 644 -D buskill/dom0/policy/80-buskill.policy $(DESTDIR)/etc/qubes/policy.d/80-buskill.policy
	install -m 644 -D buskill/dom0/tmpfiles/buskill.conf $(DESTDIR)/usr/lib/tmpfiles.d/buskill.conf
	install -m 755 -D buskill/dom0/rpc/buskill.Trigger $(DESTDIR)/etc/qubes-rpc/buskill.Trigger
	install -m 755 -D buskill/dom0/rpc/buskill.Disarm $(DESTDIR)/etc/qubes-rpc/buskill.Disarm
	install -m 755 -D buskill/dom0/rpc/buskill.setTriggerTo $(DESTDIR)/etc/qubes-rpc/buskill.setTriggerTo
	install -m 755 -D buskill/dom0/buskill-disarm $(DESTDIR)/usr/bin/buskill-disarm
	install -m 755 -D buskill/dom0/buskill-list-usb-qubes $(DESTDIR)/usr/bin/buskill-list-usb-qubes
	install -m 755 -D buskill/dom0/buskill-lock-screens $(DESTDIR)/usr/bin/buskill-lock-screens
	install -m 755 -D buskill/dom0/buskill-selfdestruct $(DESTDIR)/usr/bin/buskill-selfdestruct
	install -m 644 -D buskill/dom0/salt/buskill.sls $(DESTDIR)/srv/salt/buskill.sls
	install -m 644 -D buskill/dom0/salt/buskill-uninstall.sls $(DESTDIR)/srv/salt/buskill-uninstall.sls
	install -m 644 -D buskill/dom0/salt/buskill-dom0.sls $(DESTDIR)/srv/salt/buskill-dom0.sls
	install -m 644 -D buskill/dom0/salt/buskill-dom0-uninstall.sls $(DESTDIR)/srv/salt/buskill-dom0-uninstall.sls
	install -m 755 -D contrib/buskill-selfdestruct-diag $(DESTDIR)/usr/bin/buskill-selfdestruct-diag
	install -m 755 -D buskill/dom0/buskill-set-trigger-to $(DESTDIR)/usr/bin/buskill-set-trigger-to

install-vm:
	install -m 755 -D buskill/vm/buskill-disarm $(DESTDIR)/usr/bin/buskill-disarm
	install -m 644 -D buskill/vm/udev-rules/buskill.rules $(DESTDIR)/etc/buskill/buskill.rules
	install -m 644 -D buskill/vm/buskill.service $(DESTDIR)$(SYSLIBDIR)/systemd/system/buskill.service
	install -m 644 -D buskill/vm/80-buskill.preset $(DESTDIR)$(SYSLIBDIR)/systemd/system-preset/80-buskill.preset
	install -m 755 -D buskill/vm/rpc/buskill.LockScreen $(DESTDIR)/etc/qubes-rpc/buskill.LockScreen
	install -m 755 -D buskill/vm/suspend/buskill-pre.sh $(DESTDIR)/etc/qubes/suspend-pre.d/buskill.sh
	install -m 755 -D buskill/vm/suspend/buskill-post.sh $(DESTDIR)/etc/qubes/suspend-post.d/buskill.sh
	install -m 644 -D buskill/vm/buskill-disarm.desktop $(DESTDIR)/usr/share/applications/buskill-disarm.desktop
	install -m 755 -D buskill/vm/buskill-set-trigger-to $(DESTDIR)/usr/bin/buskill-set-trigger-to

clean:
	rm -rf pkgs
