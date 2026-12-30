# root directory to install to
DESTDIR ?= /

# USE flags, yes or no
BETAS ?= no
CLANG ?= no
DESKTOP ?= no
DESKTOP_EXTRA ?= no
LAPTOP_EXTRA ?= no
STEAMDECK_EXTRA ?= no
SERVER ?= no
BINPKG_CLIENT_LLVM ?= no
BINPKG_BUILD_HOST ?= no

install: $(PATCHES)
ifeq ($(SERVER),yes)
	install -Dm644 -t $(DESTDIR)/etc/containers \
		etc/containers/containers.conf \
		etc/containers/storage.conf

	install -Dm644 -t $(DESTDIR)/etc/containers/systemd \
		etc/containers/systemd/authentik-ldap-outpost.container \
		etc/containers/systemd/authentik-postgresql.container \
		etc/containers/systemd/authentik-server.container \
		etc/containers/systemd/authentik-worker.container \
		etc/containers/systemd/authentik.network \
		etc/containers/systemd/crafty.container \
		etc/containers/systemd/crafty.network \
		etc/containers/systemd/dawarich-app.container \
		etc/containers/systemd/dawarich-database.container \
		etc/containers/systemd/dawarich-photon.container \
		etc/containers/systemd/dawarich-redis.container \
		etc/containers/systemd/dawarich.network \
		etc/containers/systemd/dawarich.pod \
		etc/containers/systemd/glance-app.container \
		etc/containers/systemd/glance-podman-socket-proxy.container \
		etc/containers/systemd/glance.network \
		etc/containers/systemd/glance.pod \
		etc/containers/systemd/grafana-app.container \
		etc/containers/systemd/grafana-prometheus.container \
		etc/containers/systemd/grafana.network \
		etc/containers/systemd/grafana.pod \
		etc/containers/systemd/home-assistant.container \
		etc/containers/systemd/immich-database.container \
		etc/containers/systemd/immich-machine-learning.container \
		etc/containers/systemd/immich-server.container \
		etc/containers/systemd/immich-valkey.container \
		etc/containers/systemd/immich.network \
		etc/containers/systemd/immich.pod \
		etc/containers/systemd/jellyfin.container \
		etc/containers/systemd/jellyfin.network \
		etc/containers/systemd/maptile-cache.container \
		etc/containers/systemd/maptile-cache.network \
		etc/containers/systemd/navidrome.container \
		etc/containers/systemd/navidrome.network \
		etc/containers/systemd/nextcloud-database.container \
		etc/containers/systemd/nextcloud-notify_push.container \
		etc/containers/systemd/nextcloud-server.container \
		etc/containers/systemd/nextcloud-valkey.container \
		etc/containers/systemd/nextcloud.network \
		etc/containers/systemd/nextcloud.pod \
		etc/containers/systemd/peanut.container \
		etc/containers/systemd/peanut.network \
		etc/containers/systemd/scrutiny-collector.container \
		etc/containers/systemd/scrutiny-influxdb.container \
		etc/containers/systemd/scrutiny-web.container \
		etc/containers/systemd/scrutiny.network \
		etc/containers/systemd/scrutiny.pod \
		etc/containers/systemd/searxng-anubis.container \
		etc/containers/systemd/searxng-core.container \
		etc/containers/systemd/searxng-valkey.container \
		etc/containers/systemd/searxng.network \
		etc/containers/systemd/searxng.pod \
		etc/containers/systemd/speedtest-tracker-app.container \
		etc/containers/systemd/speedtest-tracker-apprise.container \
		etc/containers/systemd/speedtest-tracker.network \
		etc/containers/systemd/speedtest-tracker.pod \
		etc/containers/systemd/stalwart.container \
		etc/containers/systemd/stalwart.network \
		etc/containers/systemd/syncthing-server.container \
		etc/containers/systemd/syncthing.network \
		etc/containers/systemd/syncthing.pod \
		etc/containers/systemd/tmodloader.build \
		etc/containers/systemd/tmodloader.container \
		etc/containers/systemd/tmodloader.network \
		etc/containers/systemd/tubearchivist-app.container \
		etc/containers/systemd/tubearchivist-elasticsearch.container \
		etc/containers/systemd/tubearchivist-pot-provider.container \
		etc/containers/systemd/tubearchivist-redis.container \
		etc/containers/systemd/tubearchivist.network \
		etc/containers/systemd/tubearchivist.pod \
		etc/containers/systemd/unifi-app.container \
		etc/containers/systemd/unifi-database.container \
		etc/containers/systemd/unifi.network \
		etc/containers/systemd/unifi.pod \
		etc/containers/systemd/vaultwarden.container \
		etc/containers/systemd/vaultwarden.network \
		etc/containers/systemd/whatsupdocker-app.container \
		etc/containers/systemd/whatsupdocker-podman-socket-proxy.container \
		etc/containers/systemd/whatsupdocker.network \
		etc/containers/systemd/whatsupdocker.pod \
		etc/containers/systemd/znc.container \
		etc/containers/systemd/znc.network

	install -Dm644 -t $(DESTDIR)/var/lib/containerfiles/immich \
		var/lib/containerfiles/immich/helmet.json

	install -Dm644 -t $(DESTDIR)/var/lib/containerfiles/tmodloader \
		var/lib/containerfiles/tmodloader/Containerfile \
		var/lib/containerfiles/tmodloader/entry-point.sh
endif

	install -Dm644 -t $(DESTDIR)/etc/default \
		etc/default/scx

	install -Dm644 -t $(DESTDIR)/etc/dracut.conf.d \
		etc/dracut.conf.d/00-defaults.conf \
		etc/dracut.conf.d/10-compress.conf \
		etc/dracut.conf.d/20-bootvine.conf

ifeq ($(SERVER),yes)
	install -Dm644 -t $(DESTDIR)/etc/haproxy \
		etc/haproxy/hostnames.map

	install -Dm644 -t $(DESTDIR)/etc/haproxy/conf.d \
		etc/haproxy/conf.d/00-global.cfg \
		etc/haproxy/conf.d/10-certificates.cfg \
		etc/haproxy/conf.d/20-defaults.cfg \
		etc/haproxy/conf.d/40-frontends-http.cfg \
		etc/haproxy/conf.d/40-frontends-tcp.cfg \
		etc/haproxy/conf.d/50-backends-http.cfg \
		etc/haproxy/conf.d/50-backends-tcp.cfg

	install -Dm644 -t $(DESTDIR)/etc/haproxy/ssl \
		etc/haproxy/ssl/.keep
endif

	# Kernel Config Specs
	install -Dm644 -t $(DESTDIR)/etc/kernel/config.d \
		etc/kernel/config.d/00-systemd.config \
		etc/kernel/config.d/03-zram.config \
		etc/kernel/config.d/04-no-vm.config \
		etc/kernel/config.d/06-compress.config \
		etc/kernel/config.d/07-uki.config

ifeq ($(SERVER),yes)
	install -Dm644 -t $(DESTDIR)/etc/kernel/config.d \
		etc/kernel/config.d/20-server.config
endif

	install -Dm644 -t $(DESTDIR)/etc/kmscon \
		etc/kmscon/kmscon.conf

	# Locales
	install -Dm644 -t $(DESTDIR)/etc \
		etc/locale.conf \
		etc/locale.gen

	# Pipewire
ifeq ($(DESKTOP_EXTRA),yes)
	install -Dm644 -t $(DESTDIR)/etc/pipewire/pipewire.conf.d \
		etc/pipewire/pipewire.conf.d/00-desktop_extra-rates.conf
endif

	# Profile / Environment
	install -Dm644 -t $(DESTDIR)/etc/profile.d \
		etc/profile.d/respect-xdg-dirs.sh
ifeq ($(DESKTOP),yes)
	install -Dm644 -t $(DESTDIR)/etc/profile.d \
		etc/profile.d/desktop-misc.sh \
		etc/profile.d/kde-xcursors.sh \
		etc/profile.d/makemkv-libmmdb.sh \
		etc/profile.d/plasma-preload.sh \
		etc/profile.d/vulkan-video.sh
endif

	install -Dm644 -t $(DESTDIR)/etc/polkit-1/rules.d \
		etc/polkit-1/rules.d/10-admin.rules

	# Portage and Friends
ifeq ($(BINPKG_CLIENT_LLVM),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/binrepos.conf \
		etc/portage/binrepos.conf/fetchcommand.conf \
		etc/portage/binrepos.conf/binpkgs-llvm.conf
endif

	install -Dm644 -t $(DESTDIR)/etc/portage/env \
		etc/portage/env/autoconf-2_72 \
		etc/portage/env/autoconf-2_73-std-17 \
		etc/portage/env/clang-21 \
		etc/portage/env/gcc \
		etc/portage/env/gcc-libcxx \
		etc/portage/env/glibc-clang \
		etc/portage/env/gnu-objcopy \
		etc/portage/env/ignore_tc-ld-force-bfd \
		etc/portage/env/ld-allow-shlib-undefined \
		etc/portage/env/ld-allow-undefined-version \
		etc/portage/env/ld-bfd \
		etc/portage/env/ld-m-x86_64 \
		etc/portage/env/libcxx-experimental-library \
		etc/portage/env/libcxx-typeinfo \
		etc/portage/env/libstdcpp \
		etc/portage/env/limit-jobs-halfnproc \
		etc/portage/env/llvm-22 \
		etc/portage/env/no-ccache \
		etc/portage/env/no-icf \
		etc/portage/env/no-lto \
		etc/portage/env/no-mold \
		etc/portage/env/no-optimize \
		etc/portage/env/no-polly \
		etc/portage/env/no-prepend-llvm-path \
		etc/portage/env/no-splitdebug \
		etc/portage/env/no-strict-warn \
		etc/portage/env/pypy-linker_so \
		etc/portage/env/rust-bgo-953109 \
		etc/portage/env/sccache \
		etc/portage/env/telegram-desktop-job-limit

	install -Dm644 -t $(DESTDIR)/etc/portage/env/net-im \
		etc/portage/env/net-im/telegram-desktop

	install -Dm644 -t $(DESTDIR)/etc/portage/package.accept_keywords \
		etc/portage/package.accept_keywords/00-sysbits \
		etc/portage/package.accept_keywords/90-misc
ifeq ($(BETAS),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/package.accept_keywords \
		etc/portage/package.accept_keywords/10-openjdk \
		etc/portage/package.accept_keywords/20-llvm \
		etc/portage/package.accept_keywords/21-boost \
		etc/portage/package.accept_keywords/25-systemd \
		etc/portage/package.accept_keywords/30-glibc \
		etc/portage/package.accept_keywords/35-mesa \
		etc/portage/package.accept_keywords/40-ffmpeg \
		etc/portage/package.accept_keywords/45-scx \
		etc/portage/package.accept_keywords/50-qt \
		etc/portage/package.accept_keywords/60-kernel-rcs \
		etc/portage/package.accept_keywords/95-misc-betas
endif
ifeq ($(SERVER),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/package.accept_keywords \
		etc/portage/package.accept_keywords/05-server
endif

	install -Dm644 -t $(DESTDIR)/etc/portage/package.env \
		etc/portage/package.env/05-build-options \
		etc/portage/package.env/15-general-fixes
ifeq ($(CLANG),yes)
	install -m644 -t $(DESTDIR)/etc/portage/package.env \
		etc/portage/package.env/10-llvm-fixes
endif
ifeq ($(BINPKG_BUILD_HOST),yes)
	install -m644 -t $(DESTDIR)/etc/portage/package.env \
		etc/portage/package.env/20-binpkg-builder
endif

	install -Dm644 -t $(DESTDIR)/etc/portage/package.mask \
		etc/portage/package.mask/00-versions \
		etc/portage/package.mask/01-repos \
		etc/portage/package.mask/10-openjdk-bin \
		etc/portage/package.mask/20-zig

	install -Dm644 -t $(DESTDIR)/etc/portage/package.unmask \
		etc/portage/package.unmask/01-repos
ifeq ($(BETAS),yes)
	install -m644 -t $(DESTDIR)/etc/portage/package.unmask \
		etc/portage/package.unmask/02-qt6 \
		etc/portage/package.unmask/05-mesa \
		etc/portage/package.unmask/06-kde-gear \
		etc/portage/package.unmask/06-kde-plasma \
		etc/portage/package.unmask/07-mangohud \
		etc/portage/package.unmask/08-glib \
		etc/portage/package.unmask/09-haskell \
		etc/portage/package.unmask/10-python \
		etc/portage/package.unmask/11-openssl \
		etc/portage/package.unmask/12-steam \
		etc/portage/package.unmask/13-makemkv \
		etc/portage/package.unmask/14-rust
endif

	install -Dm644 -t $(DESTDIR)/etc/portage/package.use \
		etc/portage/package.use/10-alternatives
ifeq ($(DESKTOP),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/package.use \
		etc/portage/package.use/00-desktop-global \
		etc/portage/package.use/20-desktop-toolchain \
		etc/portage/package.use/30-desktop-32bit \
		etc/portage/package.use/40-desktop-python-targets \
		etc/portage/package.use/50-desktop-llvm-slots \
		etc/portage/package.use/60-desktop-no-X \
		etc/portage/package.use/90-desktop-other
endif
ifeq ($(DESKTOP_EXTRA),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/package.use \
		etc/portage/package.use/01-desktop_extra-global \
		etc/portage/package.use/91-desktop_extra-other
endif
ifeq ($(LAPTOP_EXTRA),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/package.use \
		etc/portage/package.use/01-laptop_extra-global \
		etc/portage/package.use/91-laptop_extra-other
endif
ifeq ($(STEAMDECK_EXTRA),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/package.use \
		etc/portage/package.use/01-steamdeck_extra-global \
		etc/portage/package.use/91-steamdeck_extra-other
endif
ifeq ($(SERVER),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/package.use \
		etc/portage/package.use/00-server-global \
		etc/portage/package.use/90-server-other
endif

	$(MAKE) install-patches

	install -Dm755 -t $(DESTDIR)/etc/portage/postsync.d \
		etc/portage/postsync.d/*

ifeq ($(DESKTOP),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/profile/package.use.mask \
		etc/portage/profile/package.use.mask/features
endif
ifeq ($(BETAS),yes)
	install -Dm644 -T etc/portage/profile/use.mask~betas \
		$(DESTDIR)/etc/portage/profile/use.mask

	install -Dm644 -t $(DESTDIR)/etc/portage/profile/package.use.mask \
		etc/portage/profile/package.use.mask/llvm-slots
endif

	install -Dm644 -t $(DESTDIR)/etc/portage/repos.conf \
		etc/portage/repos.conf/gentoo.conf
ifeq ($(DESKTOP),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/repos.conf \
		etc/portage/repos.conf/desktop.conf
endif
ifeq ($(SERVER),yes)
	install -Dm644 -t $(DESTDIR)/etc/portage/repos.conf \
		etc/portage/repos.conf/server.conf
endif
		
	install -Dm644 -t $(DESTDIR)/etc/portage/sets \
		etc/portage/sets/*
		
	install -Dm644 -t $(DESTDIR)/etc/portage \
		etc/portage/bashrc

ifeq ($(DESKTOP),yes)
ifeq ($(BINPKG_CLIENT_LLVM),yes)
	install -Dm644 -T etc/portage/make.conf.desktop.binclient \
		$(DESTDIR)/etc/portage/make.conf
else
	install -Dm644 -T etc/portage/make.conf.desktop.binhost \
		$(DESTDIR)/etc/portage/make.conf
endif
endif
ifeq ($(SERVER),yes)
	install -Dm644 -T etc/portage/make.conf.server \
		$(DESTDIR)/etc/portage/make.conf
endif

ifeq ($(DESKTOP),yes)
	install -Dm644 -t $(DESTDIR)/etc/proton/proton-cachyos-portage \
		etc/proton/proton-cachyos-portage/user_settings.py

	install -Dm644 -t $(DESTDIR)/etc/proton/proton-ge-custom-portage \
		etc/proton/proton-ge-custom-portage/user_settings.py
endif

	install -Dm644 -t $(DESTDIR)/etc/eixrc \
		etc/eixrc/02-theming \
		etc/eixrc/10-cache-methods

ifeq ($(STEAMDECK_EXTRA),yes)
	install -Dm644 -t $(DESTDIR)/etc/pam.d \
		etc/pam.d/kde \
		etc/pam.d/sddm
endif

	install -Dm644 -t $(DESTDIR)/etc/sudoers.d \
		etc/sudoers.d/00-defaults

	install -Dm755 -t $(DESTDIR)/usr/bin \
		usr/bin/bchsnap \
		usr/bin/flang-compat-wrapper \
		usr/bin/gentoo-os-age \
		usr/bin/haproxy-crt-store-dumper \
		usr/bin/multi-pycargoebuild \
		usr/bin/oldrebuild

ifeq ($(DESKTOP),yes)
	install -Dm755 -t $(DESTDIR)/usr/lib/NetworkManager/conf.d \
		usr/lib/NetworkManager/conf.d/10-ip6-privacy.conf \
		usr/lib/NetworkManager/conf.d/30-iwd-autoconnect.conf
endif

	install -Dm644 -t $(DESTDIR)/usr/lib/sysctl.d \
		usr/lib/sysctl.d/55-bbr3.conf

	install -Dm644 -t $(DESTDIR)/usr/lib/systemd/system \
		usr/lib/systemd/system/bcachefs-scrub@.service \
		usr/lib/systemd/system/bcachefs-scrub@.timer \
		usr/lib/systemd/system/btrfs-scrub@.service \
		usr/lib/systemd/system/btrfs-scrub@.timer \
		usr/lib/systemd/system/haproxy-crt-store-dumper.service \
		usr/lib/systemd/system/haproxy-crt-store-dumper.timer \
		usr/lib/systemd/system/nextcloud-background.service \
		usr/lib/systemd/system/nextcloud-background.timer \
		usr/lib/systemd/system/var-tmp-portage.mount

	# static units, relative symlink in /usr/lib
	install -d $(DESTDIR)/usr/lib/systemd/system/local-fs.target.wants
	ln -sf -t $(DESTDIR)/usr/lib/systemd/system/local-fs.target.wants \
		../var-tmp-portage.mount

	# units with install target, as preset
	install -Dm644 -t $(DESTDIR)/usr/lib/systemd/system-preset \
		usr/lib/systemd/system-preset/10-base.preset

	# units with install target, absolute symlink in /etc
	install -d $(DESTDIR)/etc/systemd/system/sysinit.target.wants
	ln -sf -t $(DESTDIR)/etc/systemd/system/sysinit.target.wants \
		/usr/lib/systemd/system/bootvine.service

	install -d $(DESTDIR)/etc/systemd/system/shutdown.target.wants
	ln -sf -t $(DESTDIR)/etc/systemd/system/shutdown.target.wants \
		/usr/lib/systemd/system/bootvine-shutdown.service

	# units with install alias, symlink masking what they replace in /etc
	install -d $(DESTDIR)/etc/systemd/system
	ln -sf /usr/lib/systemd/system/dbus-broker.service \
		$(DESTDIR)/etc/systemd/system/dbus.service

	install -d $(DESTDIR)/etc/systemd/user
	ln -sf /usr/lib/systemd/user/dbus-broker.service \
		$(DESTDIR)/etc/systemd/user/dbus.service

ifeq ($(DESKTOP),yes)
	# plasma-login-manager default
	install -Dm644 -t $(DESTDIR)/usr/lib/systemd/system/plasmalogin.service.d \
		usr/lib/systemd/system/plasmalogin.service.d/10-kmscon.conf

	install -d $(DESTDIR)/etc/systemd/system
	ln -sf /usr/lib/systemd/system/plasmalogin.service \
		$(DESTDIR)/etc/systemd/system/display-manager.service

	install -Dm644 -t $(DESTDIR)/usr/lib/systemd/system-preset \
		usr/lib/systemd/system-preset/15-desktop.preset
endif

ifeq ($(SERVER),yes)
	install -Dm644 -t $(DESTDIR)/usr/lib/systemd/system/podman-auto-update.timer.d \
		usr/lib/systemd/system/podman-auto-update.timer.d/20-schedule.conf

	install -d $(DESTDIR)/etc/systemd/system/timers.target.wants
	ln -sf -t $(DESTDIR)/etc/systemd/system/timers.target.wants \
		/usr/lib/systemd/system/podman-auto-update.timer

	install -Dm644 -t $(DESTDIR)/usr/lib/systemd/system-preset \
		usr/lib/systemd/system-preset/15-server.preset
endif

	install -Dm644 -t $(DESTDIR)/usr/lib/systemd/system.conf.d \
		usr/lib/systemd/system.conf.d/10-accounting.conf

	install -Dm644 -t $(DESTDIR)/usr/lib/systemd/user \
		usr/lib/systemd/user/google-drive-ocamlfuse@.service

	install -Dm644 -t $(DESTDIR)/usr/lib/systemd/zram-generator.conf.d \
		usr/lib/systemd/zram-generator.conf.d/00-swap.conf

ifeq ($(SERVER),yes)
	# DESKTOP profiles pull this from cachyos-settings
	install -Dm644 -t $(DESTDIR)/usr/lib/udev/rules.d \
		usr/lib/udev/rules.d/60-ioschedulers.rules
endif

	install -Dm644 -t $(DESTDIR)/usr/share/sysbits/portage \
		usr/share/sysbits/portage/bashrc-utils.sh \
		usr/share/sysbits/portage/gentoo_mirrors.list \
		usr/share/sysbits/portage/ninja_prettifier.pl

	install -Dm644 -t $(DESTDIR)/usr/share/sysbits/portage/make.conf.d \
		usr/share/sysbits/portage/make.conf.d/defaults.conf \
		usr/share/sysbits/portage/make.conf.d/directories.conf \
		usr/share/sysbits/portage/make.conf.d/fetchcommand.conf \
		usr/share/sysbits/portage/make.conf.d/jobserver.conf \
		usr/share/sysbits/portage/make.conf.d/scheduling-priority.conf

# extra targets for "recursive" installs
PATCHES := $(patsubst %.patch,$(DESTDIR)/%.patch,$(wildcard etc/portage/patches/*/*/*.patch))
install-patches: $(PATCHES)
$(DESTDIR)/etc/portage/patches/%.patch: etc/portage/patches/%.patch
	install -Dm644 -t "$(dir $@)" "$<"

.PHONY: install
