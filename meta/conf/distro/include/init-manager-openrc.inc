# Use OpenRC for system initialization - Alpine Linux style
DISTRO_FEATURES:append = " openrc"
DISTRO_FEATURES_BACKFILL_CONSIDERED:append = " systemd sysvinit"

# OpenRC init manager (using busybox as base, similar to Alpine)
VIRTUAL-RUNTIME_init_manager ??= "busybox"
VIRTUAL-RUNTIME_initscripts ??= "initscripts"
VIRTUAL-RUNTIME_login_manager ??= "busybox"

# Device management with mdev (BusyBox style, like Alpine)
VIRTUAL-RUNTIME_dev_manager ??= "busybox-mdev"

# Core services - Alpine Linux minimal setup
VIRTUAL-RUNTIME_base-utils ??= "busybox"
VIRTUAL-RUNTIME_base-utils-hwclock ??= "busybox-hwclock"
VIRTUAL-RUNTIME_base-utils-syslog ??= "busybox-syslog"