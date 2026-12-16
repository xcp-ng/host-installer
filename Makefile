# destinations
DESTDIR =
INSTALLER_DIR = /opt/xensource/installer
EFI_DIR = /EFI/xenserver
SERVICE_DIR = usr/lib/systemd/system
# multipath.conf to be taken as a base
XS_MPATH_CONF = /etc/multipath.conf

INSTALL = install

install:
	$(INSTALL) -d $(DESTDIR)/usr/bin
	$(INSTALL) -m755 support.sh $(DESTDIR)/usr/bin
	$(INSTALL) -d $(DESTDIR)$(INSTALLER_DIR)/tui/installer/
	$(INSTALL) -m755 init $(DESTDIR)$(INSTALLER_DIR)/
	$(INSTALL) -m644 \
	        keymaps \
	        timezones \
	        answerfile.py \
	        backend.py \
	        common_criteria_firewall_rules \
	        constants.py \
	        disktools.py \
	        diskutil.py \
	        dmvutil.py \
	        driver.py \
	        generalui.py \
	        hardware.py \
	        install.py \
	        netinterface.py \
	        netutil.py \
	        product.py \
	        report.py \
	        repository.py \
	        restore.py \
	        scripts.py \
	        snackutil.py \
	        uicontroller.py \
	        upgrade.py \
	        util.py \
	        xelogging.py \
	    $(DESTDIR)$(INSTALLER_DIR)/
	$(INSTALL) -m644 \
	        tui/__init__.py \
	        tui/init.py \
	        tui/network.py \
	        tui/progress.py \
	        tui/repo.py \
	    $(DESTDIR)$(INSTALLER_DIR)/tui/
	$(INSTALL) -m644 \
	        tui/installer/__init__.py \
	        tui/installer/screens.py \
	    $(DESTDIR)$(INSTALLER_DIR)/tui/installer/

 # Startup files
	$(INSTALL) -d \
	    $(DESTDIR)/$(SERVICE_DIR) \
	    $(DESTDIR)/etc/modprobe.d \
	    $(DESTDIR)/etc/modules-load.d \
	    $(DESTDIR)/etc/dracut.conf.d \
	    $(DESTDIR)/etc/systemd/system/systemd-udevd.d \
	    $(DESTDIR)/etc/systemd/system.conf.d

	$(INSTALL) -m644 startup/functions $(DESTDIR)/$(INSTALLER_DIR)
	$(INSTALL) -m644 startup/bnx2x.conf $(DESTDIR)/etc/modprobe.d/
	$(INSTALL) -m644 startup/blacklist $(DESTDIR)/etc/modprobe.d/installer-blacklist.conf
	$(INSTALL) -m644 startup/modprobe.mlx4 $(DESTDIR)/etc/modprobe.d/mlx4.conf
	$(INSTALL) -m644 startup/iscsi-modules $(DESTDIR)/etc/modules-load.d/iscsi.conf
	$(INSTALL) -m755 startup/preinit startup/S05ramdisk $(DESTDIR)/$(INSTALLER_DIR)/
	$(INSTALL) -m644 startup/systemd-udevd_depmod.conf $(DESTDIR)/etc/systemd/system/systemd-udevd.d/installer.conf
	$(INSTALL) -m644 startup/systemd-installer.conf $(DESTDIR)/etc/systemd/system.conf.d/installer.conf

 # Generate a multipath configuration from the installed copy, removing
 # the blacklist and blacklist_exception sections.
	sed 's/\(^[[:space:]]*find_multipaths[[:space:]]*\)strict/\1yes/' \
	    < $(XS_MPATH_CONF) \
	    > $(DESTDIR)/etc/multipath.conf.ifmultiple

 # Generate a multipath configuration from the installed copy, removing
 # the blacklist and blacklist_exception sections.
	sed 's/\(^[[:space:]]*find_multipaths[[:space:]]*\)strict/\1greedy/' \
	    < $(XS_MPATH_CONF) \
	    > $(DESTDIR)/etc/multipath.conf.enabled

 # bootloader files
	$(INSTALL) -D -m644 bootloader/grub.cfg $(DESTDIR)$(EFI_DIR)/grub.cfg
	$(INSTALL) -D -m644 bootloader/grub.cfg $(DESTDIR)$(EFI_DIR)/grub-usb.cfg

	patch < bootloader/grub-usb.patch $(DESTDIR)$(EFI_DIR)/grub-usb.cfg

	printf "echo Skipping initrd creation in the installer\nexit 0\n" \
	    > $(DESTDIR)/etc/dracut.conf.d/installer.conf
