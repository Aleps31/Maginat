# Maginat

An independent Linux distribution built from scratch following **Linux From Scratch 12.4** (SysV init, no systemd), with the **Xfce** desktop.

**Latest release: [0.1.4](https://github.com/Aleps31/Maginat/releases/tag/v0.1.4)** · Website: https://aleps31.github.io/Maginat/ · Italiano: [README.it.md](README.it.md) · Español: [README.es.md](README.es.md)

## Status

Maginat 0.1.4 is an official release of a young project (0.x series). It has been tested in virtual machines (live session and installation); the live session also ran on a Dell Vostro 15-3568 (Intel graphics). The installer has not been tested on every kind of hardware yet: please tell us how it goes in the Discussions.

## Screenshots

![Desktop](screenshots/desktop-0.1.4.png)
![Widgets](screenshots/widget-0.1.4.png)
![Games](screenshots/giochi-0.1.4.png)
![Store](screenshots/negozio-0.1.4.png)
![Maginat commands](screenshots/comandi-0.1.4.png)
![Maginat USB](screenshots/usb-0.1.4.png)
![Printers](screenshots/stampanti-0.1.4.png)
![RAM (free -m)](screenshots/ram-free-0.1.4.png)
![Maginat 0.1.4 installed on an ASUS ET2011E (fastfetch)](screenshots/fastfetch-0.1.4.png)

## What is included

- Xfce with a custom theme, cursors, top bar and dock; 50 wallpapers
- Mullvad Browser, LibreOffice, Tutanota Desktop, mtPaint, 7-Zip and Xarchiver (Thunderbird, Shotcut, OBS Studio, Pika Backup and many more apps are one click away in the Store)
- Desktop widgets of your choice: clock, calendar, weather, system monitor, battery and network, notes
- Printing and scanning: driverless printers and scanners (USB/network), plus HPLIP (print only), brlaser (Brother) and splix (Samsung, Xerox, Dell, Lexmark, Toshiba) drivers, plus Epson, foo2zjs (HP LaserJet 1018/1020/P1102 and others) and about 4300 Foomatic profiles
- Wi-Fi, Bluetooth, sound and power management; firewall enabled by default
- Video acceleration (VA-API, VDPAU) and Vulkan on Intel, AMD and other GPUs supported by Mesa
- Maginat Store (Flatpak/Flathub), Update Maginat, Maginat Commands (the most used `magi` commands) and Maginat USB (writes an ISO image to a USB stick)
- Blackjack and Poker games
- Graphical installer for BIOS and UEFI, with a slideshow and a real progress bar: erase a whole disk, use an existing partition, use the free space of a disk (nothing is erased) or install on a USB drive that boots on any PC; optional disk encryption (LUKS2)
- Interface in English, Italian and Spanish

## What is new in 0.1.4

- **Linux kernel 6.18.63** with the CPU microcode (Intel and AMD) built in, so CPUs are updated from the very first moment of boot. Modules are signed with the Maginat key: it works with Secure Boot. Added drivers for NPUs (Intel ivpu, AMD amdxdna) and for AMD PMF power management
- **Video and graphics**: Mesa 25.1.8 rebuilt with video acceleration (VA-API, VDPAU) and Vulkan; Intel iHD video driver (Broadwell and newer) and i965 (older Intel GPUs)
- **Compressed archives**: 7-Zip, Xarchiver and the "Create archive / Extract here" menu in the file manager
- **Fingerprint reader** (fprintd): a "Fingerprint reader" tool is included; fingerprint login is **off by default**
- **Broadcom Wi-Fi** (proprietary `wl` driver): **off by default**; it is enabled only on request with the "Broadcom Wi-Fi driver (wl)" tool, which shows the license first
- **ASUS wired keyboards** (such as the one of the ASUS ET2011E) now work
- **50 wallpapers** (were 44)
- **Games** (Blackjack and Poker): cards with the artwork of a classic deck, with court cards and pip layouts like real cards
- **Store**: new apps to install with one click: Shotcut (video editor), OBS Studio (screen recording) and Pika Backup (backups)
- **New look** for the installer progress bar, **Maginat USB** and **Maginat Commands**; desktop widgets without the Quick links one; GRUB boot screens with a theme for each language
- **Safer disk choice**: the installer and Maginat USB do not list the disk the live session started from, so it cannot be erased by mistake
- ISO about 1.64 GB; RAM at idle under 600 MB on a real laptop (live session)

## Download and installation

Get the ISO from the [Releases](https://github.com/Aleps31/Maginat/releases) page, verify its SHA-256 (`sha256sum -c SHA256SUMS`), write it to a USB stick (4 GB or more) and boot it. Requirements: x86-64-v2 PC (processor from about 2009 or newer), 2 GB of RAM (4 GB recommended), at least 20 GB of disk to install.

| File | Notes |
|---|---|
| maginat-0.1.4.iso | bootable live + installer, about 1.64 GB |
| maginat-sviluppo-0.1.4.tar.xz | development tools, downloaded by the Store (do not rename) |
| maginat-0.1.4-sources.tar | sources of new or changed packages, kernel config |
| SHA256SUMS | checksums |

SHA-256 of the ISO: `e255892be352e74fd0cdebd65c6e1ff206c6a789b81ccf21cbcd1369f96ccb33`

In the live session the user is `utente` and the password is `maginat` (only needed to unlock the screen).

**Already using 0.1.3?** 0.1.4 is not offered through "Update Maginat": download the new ISO.

### Secure Boot

Maginat boots with Secure Boot on. The first time on each computer you must enroll the Maginat key (it stays in the firmware, it also covers the installed system):

1. Boot the ISO. A message explains what is going on, then a **blue screen (MokManager)** appears: press a key within 10 seconds.
2. Choose **Enroll key from disk**, select `maginat-sb.cer`, then **Continue**, **Yes**, **Reboot**.
3. Boot the ISO again: now it starts normally.

Alternatives: try it in a virtual machine, or turn Secure Boot off in the firmware settings. If your PC uses **BitLocker** or device encryption, changing Secure Boot settings can ask for the recovery key at the next Windows start: have it ready, or prefer the first option.

## Boot menu

1. **Maginat 0.1.4**: normal start (opens the key enrollment if needed)
2. **With persistence**: keeps your files on the USB stick (`sudo maginat-persistenza`)
3. **Safe graphics**: for screens that stay black
4. **Compatibility**: extra options for old or unusual hardware
5. **Firmware settings**: opens the UEFI setup (UEFI only)

## Known limitations

- Secure Boot: the Maginat key must be enrolled once per computer. The kernel runs in lockdown mode: unsigned modules (for example proprietary NVIDIA drivers or VirtualBox host modules) cannot be loaded, and hibernation is not available
- Graphics: for NVIDIA cards only the free **nouveau** driver is available (the proprietary driver is planned for a future version). Intel IPU6 webcams are not supported
- Disk encryption (LUKS2): if you forget the password and lose the recovery key the data cannot be recovered; `/boot` is not encrypted; encrypting an existing partition needs a second partition (at least 512 MiB) on the same disk for `/boot`
- Shrinking a partition (installer option 5) is **experimental**: it works on NTFS (Windows) and ext2/3/4 partitions, keeps their files, but a power cut or an error can still lose data, so back up first. It refuses BitLocker, hibernated Windows (Fast Startup) and file systems with errors; in those cases free some space from the other system yourself (with BitLocker, suspend it before)
- The disk password is typed with the keyboard layout chosen at installation (27 layouts, mostly European); for other keyboards (for example Greek, Cyrillic, Lithuanian, Latvian, Romanian) choose US and type it as on an American keyboard. It can only contain letters without accents, digits and common symbols
- The Broadcom `wl` driver and fingerprint login are **off by default** and have to be switched on by the user; they may not work on every device, so compatibility reports are welcome. The `wl` driver is proprietary
- Installing next to another system changes the partition table (free-space mode only adds partitions): back up important data first
- Some older Broadcom Wi-Fi cards need firmware that cannot be redistributed (b43): Maginat tells you when it is missing and offers the **Broadcom Wi-Fi firmware** utility (menu) to download it, which needs another Internet connection (Ethernet or phone USB tethering)
- Updates cover Flatpak apps, signed system packages and new Maginat versions (no new ISO needed); settings already saved in your home folder (panel, wallpaper) are not changed by a version update
- Some HP printers need a proprietary HP plug-in (not redistributable): Maginat does not contain it, but the **HP printer plug-in** utility (menu) downloads it, checks its signature and installs it (needs Internet; not yet tested with a real HP printer)
- Experimental software: do not use it on machines with data you cannot lose without a backup

## Source code

Our build scripts and configuration are in `build/`, `system/` and in the folders named after each version (`0.1.1/`, `0.1.2/`, `0.1.3/`, `0.1.4/`: `build/` scripts and `overlay/` files). Source archives are attached to each release: the base sources are in the 0.1 release, newer packages in the later ones. Official binaries come from the upstream projects listed in the sources archive.

## Credits

Designed and created by **Alessandro Pisanu ("Aleps31")**, who built the LFS base and designed and integrated the whole system. The Python, C and shell code was written and fixed together with Claude (Anthropic).

## License

Copyright (C) 2026 Alessandro Pisanu ("Aleps31"). Original code: GPL-2.0 (see `LICENSE` and `COPYRIGHT`). Anyone who copies, modifies or redistributes Maginat must keep this copyright notice and the license text, and publish the sources. The name "Maginat", its logo and its signing keys are not covered by the license: a modified version must use another name and cannot sign updates for Maginat. Every package keeps its own license (see `LICENZE.txt` in the system).

## Disclaimer

Maginat is not affiliated with the projects it includes.
