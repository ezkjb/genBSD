genBSD
======

Minimal FreeBSD 14.5-RELEASE custom build for amd64 and i386 with a stripped GENBSD kernel and an interactive bsdinstall setup.

Kernel changes
--------------

Both GENBSD.amd64 and GENBSD.i386 start from FreeBSD 14.5 MINIMAL and remove debugging, tracing, profiling, and unused subsystems (DEBUG, WITH_CTF, KDB, DDB, GDB, KDTRACE, CTF, HWPMC_HOOKS, KTRACE, AUDIT, NUMA on amd64, COMPAT_FREEBSD4 through COMPAT_FREEBSD13, QUOTA, UFS_ACL, UFS_GJOURNAL, MAC, MD_ROOT, Xen guest drivers, legacy syscons, and agp on amd64). INVARIANTS and WITNESS are also explicitly excluded alongside -RELEASE defaults.

Built-in support keeps boot and bare-metal usability intact: UFS/FFS, TMPFS, CD9660, MSDOSFS, NVMe, AHCI/ATA, USB/HID, VirtIO, Intel em, IPv6, vt, IOMMU (amd64), and COMPAT_FREEBSD32 (amd64, for Wine). Subsystems like zfs.ko, snd_hda, drm-kmod, and bhyve (vmm.ko) stay loadable as modules so they use no RAM unless loaded.

Interactive installer
---------------------

Booting the ISO runs standard interactive bsdinstall (keymap, hostname, UFS/ZFS/manual partitioning, network/Wi-Fi, timezone, services, root password, users) followed by a post-configure menu to select:

- Window manager: cwm, dwm, openbox, i3, or console only
- Graphics driver: Intel (drm-kmod / i915kms), AMD (drm-kmod / amdgpu), generic framebuffer (vesa + scfb), or low-RAM generic with GLX disabled
- Optional extras: HD Audio (snd_hda), bhyve virtualization on amd64 (vm-bhyve + UEFI firmware), wine, firefox

Xorg installs include xrandr (for multi-monitor setup and OLED software brightness), st, dmenu, hsetroot, setxkbmap, and dejavu fonts. No display manager or D-Bus is enabled by default; run startx after logging in.

Footprint
---------

In a 1 GB RAM amd64 VM on UFS inside Xorg with cwm and st open (GLX enabled):

- ~18 processes
- ~24 MB Active userspace, Xorg ~39 MB RES
- ~121-127 MB total reported by fastfetch (includes kernel wired memory and UFS buffers)
- Lower on i386 or with the no-GLX framebuffer option
- kernel.txz: ~25 MB (amd64), ~20 MB (i386)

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
