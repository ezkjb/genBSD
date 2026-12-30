#!/bin/sh
set -e

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
TARGET_ARG=${1:-all}

case "$TARGET_ARG" in
	amd64|i386)
		ARCHS="$TARGET_ARG"
		;;
	all)
		ARCHS="amd64 i386"
		;;
	*)
		echo "usage: $0 [amd64|i386|all]" >&2
		exit 1
		;;
esac

for req in \
	/usr/src/release/scripts/make-manifest.sh \
	"$ROOT/src.conf" \
	"$ROOT/boot/gfx-genbsd.lua" \
	"$ROOT/local.post-configure"
do
	if [ ! -f "$req" ]; then
		echo "missing $req" >&2
		exit 1
	fi
done

for arch in $ARCHS; do
	for req in \
		"/usr/src/release/$arch/mkisoimages.sh" \
		"/usr/src/sys/$arch/conf/MINIMAL" \
		"$ROOT/kernels/GENBSD.$arch"
	do
		if [ ! -f "$req" ]; then
			echo "missing $req" >&2
			exit 1
		fi
	done
done

sh -n "$ROOT/local.post-configure"

JOBS=$(sysctl -n hw.ncpu)
HOST_ARCH=$(uname -m)

for arch in $ARCHS; do
	cp "$ROOT/kernels/GENBSD.$arch" "/usr/src/sys/$arch/conf/GENBSD"

	if [ "$arch" != "$HOST_ARCH" ]; then
		make -C /usr/src -j"$JOBS" TARGET="$arch" TARGET_ARCH="$arch" SRCCONF="$ROOT/src.conf" kernel-toolchain
	fi

	make -C /usr/src -j"$JOBS" TARGET="$arch" TARGET_ARCH="$arch" KERNCONF=GENBSD SRCCONF="$ROOT/src.conf" buildkernel

	rm -rf "$ROOT/dist-$arch"
	mkdir -p "$ROOT/dist-$arch"
	make -C /usr/src TARGET="$arch" TARGET_ARCH="$arch" KERNCONF=GENBSD SRCCONF="$ROOT/src.conf" DISTDIR="$ROOT/dist-$arch" distributekernel packagekernel

	iso_name="FreeBSD-14.5-RELEASE-$arch-disc1.iso"
	if [ ! -f "$ROOT/$iso_name" ]; then
		fetch -o "$ROOT/$iso_name" "https://download.freebsd.org/releases/ISO-IMAGES/14.5/$iso_name"
	fi

	if [ -d "$ROOT/iso-$arch" ]; then
		chflags -R noschg "$ROOT/iso-$arch" 2>/dev/null || true
		chmod -R u+w "$ROOT/iso-$arch" 2>/dev/null || true
		rm -rf "$ROOT/iso-$arch"
	fi
	mkdir -p "$ROOT/iso-$arch"
	tar -C "$ROOT/iso-$arch" -xf "$ROOT/$iso_name"
	chmod -R u+w "$ROOT/iso-$arch"

	cp "$ROOT/dist-$arch/kernel.txz" "$ROOT/iso-$arch/usr/freebsd-dist/kernel.txz"
	rm -f "$ROOT/iso-$arch/usr/freebsd-dist/kernel-dbg.txz"
	(
		cd "$ROOT/iso-$arch/usr/freebsd-dist"
		sh /usr/src/release/scripts/make-manifest.sh *.txz > MANIFEST
	)

	rm -f "$ROOT/iso-$arch/etc/installerconfig"
	cp "$ROOT/boot/gfx-genbsd.lua" "$ROOT/iso-$arch/boot/lua/gfx-genbsd.lua"
	cat << 'EOF' > "$ROOT/iso-$arch/boot/loader.conf"
vfs.mountroot.timeout="10"
kernels_autodetect="NO"
loader_brand="genbsd"
loader_logo="none"
loader_menu_title="Welcome to genBSD"
loader_menu_multi_user_prompt="Installer"
EOF

	sed -i '' 's/: ${OSNAME:=FreeBSD}/: ${OSNAME:=genBSD}/' "$ROOT/iso-$arch/usr/share/bsdconfig/common.subr"
	sed -i '' \
		-e 's/FreeBSD Installer/genBSD Installer/g' \
		-e 's/Welcome to FreeBSD!/Welcome to genBSD!/g' \
		-e 's/FreeBSD is being installed/genBSD is being installed/g' \
		-e 's/Installation of FreeBSD complete!/Installation of genBSD complete!/g' \
		"$ROOT/iso-$arch/usr/libexec/bsdinstall/startbsdinstall"
	sed -i '' 's/im=\\r\\n%s\//im=\\r\\ngenBSD\//' "$ROOT/iso-$arch/etc/gettytab"
	printf 'genBSD 14.5\n' > "$ROOT/iso-$arch/etc/motd.template"
	printf 'genBSD 14.5\n' > "$ROOT/iso-$arch/etc/motd"

	cp "$ROOT/local.post-configure" "$ROOT/iso-$arch/usr/libexec/bsdinstall/local.post-configure"
	chmod 755 "$ROOT/iso-$arch/usr/libexec/bsdinstall/local.post-configure"

	mkdir -p "$ROOT/out"
	arch_upper=$(printf '%s' "$arch" | tr '[:lower:]' '[:upper:]')
	sh "/usr/src/release/$arch/mkisoimages.sh" -b "GENBSD_14_5_$arch_upper" "$ROOT/out/genbsd-14.5-$arch.iso" "$ROOT/iso-$arch"

	if [ -d /home/builder ]; then
		cp "$ROOT/out/genbsd-14.5-$arch.iso" "/home/builder/genbsd-14.5-$arch.iso"
		chown builder:builder "/home/builder/genbsd-14.5-$arch.iso"
	fi
done
