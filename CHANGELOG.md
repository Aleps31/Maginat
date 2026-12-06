# Changelog

Italiano · [English](#english) · [Español](#español)

## Italiano

### 0.1.4
- **Kernel Linux 6.18.63** con il microcode della CPU (Intel e AMD) incorporato. Moduli firmati con la chiave di Maginat: funziona con il Secure Boot. Aggiunti i driver per le unità NPU (Intel ivpu, AMD amdxdna) e per la gestione energetica AMD PMF.
- **Video e grafica**: Mesa 25.1.8 con accelerazione video (VA-API, VDPAU) e Vulkan; driver Intel iHD (da Broadwell in poi) e i965 (GPU Intel più vecchie).
- **Archivi compressi**: 7-Zip, Xarchiver e il menu "Crea archivio / Estrai qui" nel gestore file.
- **Lettore di impronte digitali** (fprintd) con l'utilità "Lettore di impronte"; accesso con impronta spento di default.
- **Wi-Fi Broadcom** con il driver proprietario `wl`: spento di default, si attiva con l'utilità "Driver Wi-Fi Broadcom (wl)" che mostra prima la licenza.
- **Tastiere cablate ASUS** (come quella dell'ASUS ET2011E) ora funzionano.
- **50 sfondi** (erano 44).
- **Giochi**: carte con la grafica di un mazzo classico, con figure e simboli come nelle carte vere.
- **Negozio**: nuove app Shotcut, OBS Studio e Pika Backup.
- **Stampanti**: nuova finestra Stampanti con scelta del driver (USB e stampanti senza IPP); driver Epson (ESC/P-R, serie L/ET/XP/WF), circa 4300 profili Foomatic (HP, Canon, Brother, Samsung, Lexmark, Ricoh e molte altre) e foo2zjs (HP LaserJet 1018/1020/P1102 e altre). Alcune HP LaserJet (1000, 1005, 1018, 1020, P1005-P1008, P1505) richiedono un file firmware non libero che Maginat non contiene: si scarica con `getweb 1018` (root, con Internet).
- Nuovo aspetto per la barra di avanzamento dell'installatore, Maginat USB e Comandi Maginat; widget senza quello dei collegamenti rapidi; schermate di avvio GRUB con un tema per ogni lingua.
- **Scelta del disco più sicura**: l'installatore e Maginat USB non mostrano il disco da cui è partita la sessione live.
- ISO di circa 1,64 GB; RAM a riposo sotto i 600 MB su un portatile reale (live).
- Limiti: webcam Intel IPU6 non supportate; per le schede NVIDIA solo il driver libero nouveau.

### 0.1.3
- **Secure Boot**: shim e GRUB firmati (Ubuntu 24.04), kernel firmato con la chiave di Maginat; la chiave si registra una volta per computer. Lockdown del kernel.
- **Kernel Linux 6.18.62 LTS**, con USB Attached SCSI e i driver Wi-Fi Broadcom più vecchi (b43, brcmsmac).
- **Installatore flessibile**: intero disco, partizione esistente, spazio libero accanto a un altro sistema (dual boot) o installazione portatile su chiavetta USB.
- **Riduzione di una partizione** *(sperimentale)*: l'installatore può rimpicciolire una partizione Windows (NTFS) o Linux (ext2/3/4) per fare spazio; rifiuta BitLocker, Windows ibernato e file system con errori.
- **Cifratura del disco (LUKS2)** facoltativa in tutte le modalità, con **chiave di recupero** da 16 caratteri (si può scrivere con o senza spazi).
- **Aggiornamenti di sicurezza** inclusi nella ISO: kernel 6.18.62, OpenSSL 3.5.9, curl 8.23.0, OpenSSH 10.6p2, libpng 1.6.59, xz 5.8.4, git 2.47.3, zlib 1.3.2, Python 3.13.18.
- **Aggiornamenti del sistema** firmati, kernel compreso: kernel precedente come ripiego, **Annulla l'ultimo aggiornamento**, controllo giornaliero con notifica.
- **Nuove versioni di Maginat senza nuova ISO**: Aggiorna Maginat può portare la 0.1.3 alle versioni successive con un pacchetto firmato; le impostazioni che hai modificato restano (la versione nuova si salva accanto come `.nuovo-…`) e l'aggiornamento si può annullare
- **Spagnolo** (interfaccia, app, giochi, installatore, tastiera) accanto a italiano e inglese.
- **Sessione live** direttamente sul desktop, installatore con presentazione e barra di avanzamento vera, nuovo menu di avvio.
- **Wi-Fi Broadcom con b43**: avviso quando manca il firmware e utilità "Firmware Wi-Fi Broadcom" che lo scarica sul tuo computer.
- **Plug-in stampanti HP**: utilità nel menu che scarica il plug-in proprietario di HP (richiesto da alcune stampanti), ne controlla firma e integrità, mostra la licenza di HP e lo installa. Non ancora provata con una stampante HP vera.
- **Icone dei programmi Flatpak** mostrate correttamente nel menu, nel Negozio e nel dock.
- Driver di stampa **HPLIP** (solo stampa), **brlaser** (Brother), **splix** (Samsung, Xerox, Dell, Lexmark, Toshiba).
- Widget del desktop ridisegnati, finestre e menu chiari, 44 sfondi, nuova grafica per Ventuno e Poker, "M" animata prima del login.
- Thunderbird passa dalla ISO al Negozio; ISO di circa 1,4 GB.

### 0.1.2
- Kernel 6.18 LTS e **aggiornamenti di sistema** firmati (kernel e pacchetti, senza reinstallare).
- "M" di avvio animata, icone di sistema personalizzate, sito e documentazione nuovi.

### 0.1.1
- Stampa (CUPS) e stampanti di rete, Bluetooth con cuffie, firewall (nftables), orologio (chrony), grafica Mesa/LLVM.
- Microcode della CPU aggiornato all'avvio.

### 0.1
- Prima versione pubblica: Linux From Scratch 12.4, SysV init, Xfce, installatore grafico per BIOS e UEFI.

## English

### 0.1.4
- **Linux kernel 6.18.63** with the CPU microcode (Intel and AMD) built in. Modules signed with the Maginat key: works with Secure Boot. Added drivers for NPUs (Intel ivpu, AMD amdxdna) and AMD PMF power management.
- **Video and graphics**: Mesa 25.1.8 with video acceleration (VA-API, VDPAU) and Vulkan; Intel iHD (Broadwell and newer) and i965 (older Intel GPUs) drivers.
- **Compressed archives**: 7-Zip, Xarchiver and the "Create archive / Extract here" menu in the file manager.
- **Fingerprint reader** (fprintd) with a "Fingerprint reader" tool; fingerprint login off by default.
- **Broadcom Wi-Fi** with the proprietary `wl` driver: off by default, enabled with the "Broadcom Wi-Fi driver (wl)" tool, which shows the license first.
- **ASUS wired keyboards** (like the one on the ASUS ET2011E) now work.
- **50 wallpapers** (were 44).
- **Games**: cards with the artwork of a classic deck, with court cards and pip layouts like real cards.
- **Store**: new apps Shotcut, OBS Studio and Pika Backup.
- **Printers**: new Printers window with driver choice (USB and non-IPP printers); Epson drivers (ESC/P-R, L/ET/XP/WF series), about 4300 Foomatic profiles (HP, Canon, Brother, Samsung, Lexmark, Ricoh and many more) and foo2zjs (HP LaserJet 1018/1020/P1102 and others). Some HP LaserJet models (1000, 1005, 1018, 1020, P1005-P1008, P1505) need a non-free firmware file that Maginat does not contain: download it with `getweb 1018` (root, with Internet).
- New look for the installer progress bar, Maginat USB and Maginat Commands; widgets without the Quick links one; GRUB boot screens with a theme for each language.
- **Safer disk choice**: the installer and Maginat USB do not list the disk the live session started from.
- ISO of about 1.64 GB; RAM at idle under 600 MB on a real laptop (live).
- Limits: Intel IPU6 webcams not supported; for NVIDIA cards only the free nouveau driver.

### 0.1.3
- **Secure Boot**: signed shim and GRUB (Ubuntu 24.04), kernel signed with the Maginat key; enroll the key once per computer. Kernel lockdown.
- **Linux kernel 6.18.62 LTS**, with USB Attached SCSI and the older Broadcom Wi-Fi drivers (b43, brcmsmac).
- **Flexible installer**: whole disk, existing partition, free space next to another system (dual boot) or portable installation on a USB drive.
- **Partition shrinking** *(experimental)*: the installer can shrink a Windows (NTFS) or Linux (ext2/3/4) partition to make room; it refuses BitLocker, hibernated Windows and file systems with errors.
- Optional **disk encryption (LUKS2)** in every mode, with a 16-character **recovery key** (type it with or without spaces).
- **Security updates** in the ISO: kernel 6.18.62, OpenSSL 3.5.9, curl 8.23.0, OpenSSH 10.6p2, libpng 1.6.59, xz 5.8.4, git 2.47.3, zlib 1.3.2, Python 3.13.18.
- Signed **system updates**, kernel included: previous kernel kept as fallback, **Undo last update**, daily check with notification.
- **New Maginat versions without a new ISO**: Update Maginat can move 0.1.3 to later versions with a signed package; settings you changed are kept (the new version is saved next to them as `.nuovo-…`) and the update can be undone
- **Spanish** (interface, apps, games, installer, keyboard) next to Italian and English.
- **Live session** straight to the desktop, installer with slideshow and real progress bar, new boot menu.
- **Broadcom Wi-Fi with b43**: a warning when the firmware is missing and a "Broadcom Wi-Fi firmware" tool that downloads it to your computer.
- **HP printer plug-in**: a menu tool that downloads HP's proprietary plug-in (needed by some printers), checks its signature and integrity, shows HP's license and installs it. Not yet tested with a real HP printer.
- **Flatpak app icons** now show correctly in the menu, the Store and the dock.
- Printer drivers: **HPLIP** (print only), **brlaser** (Brother), **splix** (Samsung, Xerox, Dell, Lexmark, Toshiba).
- Redesigned desktop widgets, light windows and menus, 44 wallpapers, new Blackjack and Poker graphics, animated "M" before login.
- Thunderbird moved from the ISO to the Store; ISO of about 1.4 GB.

### 0.1.2
- Kernel 6.18 LTS and signed **system updates** (kernel and packages, no reinstall).
- Animated boot "M", custom system icons, new website and documentation.

### 0.1.1
- Printing (CUPS) and network printers, Bluetooth headsets, firewall (nftables), clock (chrony), Mesa/LLVM graphics.
- CPU microcode updated at boot.

### 0.1
- First public release: Linux From Scratch 12.4, SysV init, Xfce, graphical installer for BIOS and UEFI.

## Español

### 0.1.4
- **Kernel Linux 6.18.63** con el microcódigo de la CPU (Intel y AMD) incorporado. Módulos firmados con la clave de Maginat: funciona con Secure Boot. Añadidos los controladores de las NPU (Intel ivpu, AMD amdxdna) y de la gestión de energía AMD PMF.
- **Vídeo y gráficos**: Mesa 25.1.8 con aceleración de vídeo (VA-API, VDPAU) y Vulkan; controladores Intel iHD (de Broadwell en adelante) e i965 (GPU Intel más antiguas).
- **Archivos comprimidos**: 7-Zip, Xarchiver y el menú "Crear archivo / Extraer aquí" en el gestor de archivos.
- **Lector de huellas dactilares** (fprintd) con la utilidad "Lector de huellas"; inicio de sesión con huella desactivado por defecto.
- **Wi-Fi Broadcom** con el controlador propietario `wl`: desactivado por defecto, se activa con la utilidad "Controlador Wi-Fi Broadcom (wl)", que muestra antes la licencia.
- **Teclados con cable de ASUS** (como el del ASUS ET2011E) ahora funcionan.
- **50 fondos de pantalla** (eran 44).
- **Juegos**: cartas con el diseño de una baraja clásica, con figuras y símbolos como en las cartas reales.
- **Tienda**: nuevas aplicaciones Shotcut, OBS Studio y Pika Backup.
- **Impresoras**: nueva ventana Impresoras con elección del controlador (USB e impresoras sin IPP); controladores Epson (ESC/P-R, series L/ET/XP/WF), unos 4300 perfiles Foomatic (HP, Canon, Brother, Samsung, Lexmark, Ricoh y muchas más) y foo2zjs (HP LaserJet 1018/1020/P1102 y otras). Algunos modelos HP LaserJet (1000, 1005, 1018, 1020, P1005-P1008, P1505) necesitan un archivo de firmware no libre que Maginat no incluye: se descarga con `getweb 1018` (root, con Internet).
- Nuevo aspecto de la barra de progreso del instalador, de Maginat USB y de Comandos de Maginat; widgets sin el de accesos rápidos; pantallas de arranque GRUB con un tema para cada idioma.
- **Elección de disco más segura**: el instalador y Maginat USB no muestran el disco desde el que arrancó la sesión live.
- ISO de unos 1,64 GB; RAM en reposo por debajo de 600 MB en un portátil real (live).
- Límites: webcams Intel IPU6 no compatibles; para las tarjetas NVIDIA solo el controlador libre nouveau.

### 0.1.3
- **Secure Boot**: shim y GRUB firmados (Ubuntu 24.04), kernel firmado con la clave de Maginat; la clave se registra una vez por equipo. Lockdown del kernel.
- **Kernel Linux 6.18.62 LTS**, con USB Attached SCSI y los controladores Wi-Fi Broadcom más antiguos (b43, brcmsmac).
- **Instalador flexible**: disco entero, partición existente, espacio libre junto a otro sistema (arranque dual) o instalación portátil en una memoria USB.
- **Reducción de una partición** *(experimental)*: el instalador puede reducir una partición Windows (NTFS) o Linux (ext2/3/4) para hacer espacio; rechaza BitLocker, Windows hibernado y sistemas de archivos con errores.
- **Cifrado de disco (LUKS2)** opcional en todos los modos, con **clave de recuperación** de 16 caracteres (se puede escribir con o sin espacios).
- **Actualizaciones de seguridad** en la ISO: kernel 6.18.62, OpenSSL 3.5.9, curl 8.23.0, OpenSSH 10.6p2, libpng 1.6.59, xz 5.8.4, git 2.47.3, zlib 1.3.2, Python 3.13.18.
- **Actualizaciones del sistema** firmadas, kernel incluido: kernel anterior como respaldo, **Deshacer la última actualización**, comprobación diaria con notificación.
- **Versiones nuevas de Maginat sin nueva ISO**: Actualizar Maginat puede llevar la 0.1.3 a las versiones siguientes con un paquete firmado; los ajustes que hayas cambiado se conservan (la versión nueva se guarda al lado como `.nuovo-…`) y la actualización se puede deshacer
- **Español** (interfaz, aplicaciones, juegos, instalador, teclado) junto a italiano e inglés.
- **Sesión live** directa al escritorio, instalador con presentación y barra de progreso real, nuevo menú de arranque.
- **Wi-Fi Broadcom con b43**: aviso cuando falta el firmware y utilidad "Firmware Wi-Fi Broadcom" que lo descarga en tu ordenador.
- **Complemento de impresoras HP**: utilidad en el menú que descarga el complemento propietario de HP (necesario para algunas impresoras), comprueba su firma e integridad, muestra la licencia de HP y lo instala. Aún no probada con una impresora HP real.
- **Iconos de las aplicaciones Flatpak** que ahora se ven bien en el menú, la Tienda y el dock.
- Controladores de impresión: **HPLIP** (solo impresión), **brlaser** (Brother), **splix** (Samsung, Xerox, Dell, Lexmark, Toshiba).
- Widgets del escritorio rediseñados, ventanas y menús claros, 44 fondos, nuevos gráficos de Veintiuna y Póker, "M" animada antes del inicio de sesión.
- Thunderbird pasa de la ISO a la Tienda; ISO de unos 1,4 GB.

### 0.1.2
- Kernel 6.18 LTS y **actualizaciones del sistema** firmadas (kernel y paquetes, sin reinstalar).
- "M" de arranque animada, iconos de sistema personalizados, nuevo sitio web y documentación.

### 0.1.1
- Impresión (CUPS) e impresoras de red, auriculares Bluetooth, cortafuegos (nftables), reloj (chrony), gráficos Mesa/LLVM.
- Microcódigo de la CPU actualizado al arrancar.

### 0.1
- Primera versión pública: Linux From Scratch 12.4, SysV init, Xfce, instalador gráfico para BIOS y UEFI.
