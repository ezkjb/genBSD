genBSD
======

Minimal FreeBSD 14.5-RELEASE custom build for amd64 and i386 with a stripped GENBSD kernel and an interactive bsdinstall setup.

What is included
----------------

- Custom GENBSD kernel (amd64 and i386) based on MINIMAL with debugging, tracing, profiling, FreeBSD 4-13 compat shims, Xen guest drivers, quotas, MAC, and legacy syscons removed.
- Keeps vt, nvme, COMPAT_FREEBSD32 (amd64, for Wine), INET6, USB/HID, AHCI/ATA, VirtIO, and loadable zfs.ko.
- Interactive bsdinstall with a post-install menu to pick a window manager (cwm, dwm, openbox, i3, or console only), GPU driver (Intel i915kms, AMD amdgpu, or vesa/scfb), and optional extras (snd_hda, wine, firefox).
- No display manager or D-Bus by default; run startx after login.

Files
-----

- kernels/GENBSD.amd64, kernels/GENBSD.i386: kernel configs
- src.conf: build flags
- boot/gfx-genbsd.lua: loader brand
- local.post-configure: bsdinstall post-configure hook
- build.sh: builds kernel.txz and bootable ISOs

Building
--------

Run as root on FreeBSD 14.5-RELEASE with /usr/src installed:

    sh build.sh all

Or build a single architecture:

    sh build.sh amd64
    sh build.sh i386

Output ISOs are written to out/genbsd-14.5-<arch>.iso.
