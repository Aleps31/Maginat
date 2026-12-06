# Maginat

Una distribución Linux independiente construida desde cero siguiendo **Linux From Scratch 12.4** (init SysV, sin systemd), con el escritorio **Xfce**.

**Última versión: [0.1.4](https://github.com/Aleps31/Maginat/releases/tag/v0.1.4)** · Sitio web: https://aleps31.github.io/Maginat/ · English: [README.md](README.md) · Italiano: [README.it.md](README.it.md)

## Estado

Maginat 0.1.4 es una versión oficial de un proyecto joven (serie 0.x). Se ha probado en máquinas virtuales (sesión live e instalación); la sesión live también funcionó en un Dell Vostro 15-3568 (gráficos Intel). El instalador aún no se ha probado en todo tipo de hardware: cuéntanos cómo te va en las Discussions.

## Capturas de pantalla

![Escritorio](screenshots/desktop-0.1.4.png)
![Widgets](screenshots/widget-0.1.4.png)
![Juegos](screenshots/giochi-0.1.4.png)
![Tienda](screenshots/negozio-0.1.4.png)
![Comandos de Maginat](screenshots/comandi-0.1.4.png)
![Maginat USB](screenshots/usb-0.1.4.png)
![Printers](screenshots/stampanti-0.1.4.png)
![RAM (free -m)](screenshots/ram-free-0.1.4.png)
![Maginat 0.1.4 instalada en un ASUS ET2011E (fastfetch)](screenshots/fastfetch-0.1.4.png)

## Qué incluye

- Xfce con tema, cursores, barra superior y dock personalizados; 50 fondos de pantalla
- Mullvad Browser, LibreOffice, Tutanota Desktop, mtPaint, 7-Zip y Xarchiver (Thunderbird, Shotcut, OBS Studio, Pika Backup y muchas más aplicaciones están a un clic en la Tienda)
- Widgets del escritorio a elegir: reloj, calendario, tiempo, monitor del sistema, batería y red, notas
- Impresión y escaneo: impresoras y escáneres sin controlador (USB y red), además de los controladores HPLIP (solo impresión), brlaser (Brother) y splix (Samsung, Xerox, Dell, Lexmark, Toshiba), además de Epson, foo2zjs (HP LaserJet 1018/1020/P1102 y otras) y unos 4300 perfiles Foomatic
- Wi-Fi, Bluetooth, sonido y gestión de energía; cortafuegos activo por defecto
- Aceleración de vídeo (VA-API, VDPAU) y Vulkan en Intel, AMD y otras GPU compatibles con Mesa
- Tienda de Maginat (Flatpak/Flathub), Actualizar Maginat, Comandos de Maginat (los comandos `magi` más usados) y Maginat USB (graba una imagen ISO en una memoria USB)
- Juegos Veintiuna y Póker
- Instalador gráfico para BIOS y UEFI, con presentación y barra de progreso real: borra un disco entero, usa una partición existente, usa el espacio libre de un disco (no se borra nada) o instala en una memoria USB que arranca en cualquier PC; cifrado de disco opcional (LUKS2)
- Interfaz en inglés, italiano y español

## Novedades de la 0.1.4

- **Kernel Linux 6.18.63** con el microcódigo de la CPU (Intel y AMD) incorporado, de modo que las CPU se actualizan desde el primer momento del arranque. Los módulos están firmados con la clave de Maginat: funciona con Secure Boot. Añadidos los controladores de las NPU (Intel ivpu, AMD amdxdna) y de la gestión de energía AMD PMF
- **Vídeo y gráficos**: Mesa 25.1.8 recompilado con aceleración de vídeo (VA-API, VDPAU) y Vulkan; controlador de vídeo Intel iHD (de Broadwell en adelante) e i965 (GPU Intel más antiguas)
- **Archivos comprimidos**: 7-Zip, Xarchiver y el menú "Crear archivo / Extraer aquí" en el gestor de archivos
- **Lector de huellas dactilares** (fprintd): incluye la utilidad "Lector de huellas"; el inicio de sesión con huella está **desactivado por defecto**
- **Wi-Fi Broadcom** (controlador propietario `wl`): **desactivado por defecto**; solo se activa a petición con la utilidad "Controlador Wi-Fi Broadcom (wl)", que muestra antes la licencia
- **Teclados con cable de ASUS** (como el del ASUS ET2011E) ahora funcionan
- **50 fondos de pantalla** (eran 44)
- **Juegos** (Veintiuna y Póker): cartas con el diseño de una baraja clásica, con figuras y símbolos como en las cartas reales
- **Tienda**: nuevas aplicaciones para instalar con un clic: Shotcut (editor de vídeo), OBS Studio (grabación de pantalla) y Pika Backup (copias de seguridad)
- **Nuevo aspecto** de la barra de progreso del instalador, de **Maginat USB** y de **Comandos de Maginat**; widgets del escritorio sin el de accesos rápidos; pantallas de arranque GRUB con un tema para cada idioma
- **Elección de disco más segura**: el instalador y Maginat USB no muestran el disco desde el que arrancó la sesión live, así no se puede borrar por error
- ISO de unos 1,64 GB; RAM en reposo por debajo de 600 MB en un portátil real (sesión live)

## Descarga e instalación

Descarga la ISO desde la página de [Releases](https://github.com/Aleps31/Maginat/releases), verifica su SHA-256 (`sha256sum -c SHA256SUMS`), grábala en una memoria USB (4 GB o más) y arranca desde ella. Requisitos: PC x86-64-v2 (procesador de 2009 aproximadamente o más reciente), 2 GB de RAM (se recomiendan 4 GB), al menos 20 GB de disco para instalar.

| Archivo | Notas |
|---|---|
| maginat-0.1.4.iso | live + instalador arrancable, unos 1,64 GB |
| maginat-sviluppo-0.1.4.tar.xz | herramientas de desarrollo, las descarga la Tienda (no cambiar el nombre) |
| maginat-0.1.4-sources.tar | fuentes de los paquetes nuevos o modificados, configuración del kernel |
| SHA256SUMS | sumas de verificación |

SHA-256 de la ISO: `e255892be352e74fd0cdebd65c6e1ff206c6a789b81ccf21cbcd1369f96ccb33`

En la sesión live el usuario es `utente` y la contraseña es `maginat` (solo hace falta para desbloquear la pantalla).

**¿Ya usas la 0.1.3?** La 0.1.4 no se descarga desde "Actualizar Maginat": descarga la nueva ISO.

### Secure Boot

Maginat arranca con Secure Boot activado. La primera vez en cada equipo hay que registrar la clave de Maginat (queda en el firmware y vale también para el sistema instalado):

1. Arranca la ISO. Un mensaje explica lo que ocurre y después aparece una **pantalla azul (MokManager)**: pulsa una tecla en 10 segundos.
2. Elige **Enroll key from disk**, selecciona `maginat-sb.cer` y después **Continue**, **Yes**, **Reboot**.
3. Arranca la ISO otra vez: ahora inicia con normalidad.

Alternativas: probarla en una máquina virtual o desactivar Secure Boot en la configuración del firmware. Si tu PC usa **BitLocker** o cifrado del dispositivo, cambiar la configuración de Secure Boot puede hacer que Windows pida la clave de recuperación en el siguiente arranque: téngala a mano o elige la primera opción.

## Menú de arranque

1. **Maginat 0.1.4**: arranque normal (abre el registro de la clave si hace falta)
2. **Con persistencia**: conserva tus archivos en la memoria USB (`sudo maginat-persistenza`)
3. **Gráficos seguros**: para pantallas que se quedan en negro
4. **Compatibilidad**: opciones adicionales para hardware antiguo o poco habitual
5. **Configuración del firmware**: abre la configuración UEFI (solo UEFI)

## Limitaciones conocidas

- Secure Boot: la clave de Maginat debe registrarse una vez por equipo. El kernel funciona en modo lockdown: los módulos sin firmar (por ejemplo los controladores propietarios de NVIDIA o los módulos de host de VirtualBox) no se pueden cargar y no hay hibernación
- Gráficos: para las tarjetas NVIDIA solo está el controlador libre **nouveau** (el propietario está previsto para una versión futura). Las webcams Intel IPU6 no son compatibles
- Cifrado de disco (LUKS2): si olvidas la contraseña y pierdes la clave de recuperación los datos no se pueden recuperar; `/boot` no está cifrada; para cifrar una partición existente hace falta una segunda partición (al menos 512 MiB) en el mismo disco para `/boot`
- La reducción de una partición (opción 5 del instalador) es **experimental**: funciona con particiones NTFS (Windows) y ext2/3/4 y conserva sus archivos, pero un corte de luz o un error aún pueden causar pérdida de datos, así que haz antes una copia de seguridad. Rechaza BitLocker, Windows hibernado (inicio rápido) y sistemas de archivos con errores; en esos casos libera tú el espacio desde el otro sistema (con BitLocker, suspéndelo antes)
- La contraseña del disco se escribe con la distribución elegida en la instalación (27 distribuciones, sobre todo europeas); con otros teclados (por ejemplo griego, cirílico, lituano, letón, rumano) elige US y escríbela como en un teclado estadounidense. Solo puede contener letras sin acentos, dígitos y símbolos comunes
- El controlador Broadcom `wl` y el inicio de sesión con huella están **desactivados por defecto** y los debe activar el usuario; puede que no funcionen en todos los dispositivos, así que se agradecen los informes de compatibilidad. El controlador `wl` es propietario
- Instalar junto a otro sistema modifica la tabla de particiones (el modo de espacio libre solo añade particiones): haz antes una copia de los datos importantes
- Algunas tarjetas Wi-Fi Broadcom antiguas necesitan un firmware que no se puede redistribuir (b43): Maginat avisa cuando falta y ofrece la utilidad **Firmware Wi-Fi Broadcom** (menú) para descargarlo, que necesita otra conexión a Internet (Ethernet o conexión compartida por USB del teléfono)
- Las actualizaciones cubren las aplicaciones Flatpak, los paquetes de sistema firmados y las versiones nuevas de Maginat (sin nueva ISO); los ajustes ya guardados en tu carpeta personal (panel, fondo) no se cambian con una actualización de versión
- Algunas impresoras HP necesitan un complemento propietario de HP (no redistribuible): Maginat no lo contiene, pero la utilidad **Complemento de impresoras HP** (menú) lo descarga, comprueba su firma y lo instala (hace falta Internet; aún no probada con una impresora HP real)
- Software experimental: no lo uses en equipos con datos que no puedas perder sin una copia de seguridad

## Código fuente

Nuestros scripts de construcción y la configuración están en `build/`, `system/` y en las carpetas de cada versión (`0.1.1/`, `0.1.2/`, `0.1.3/`, `0.1.4/`: scripts en `build/` y archivos en `overlay/`). Los archivos de fuentes se adjuntan a cada release: las fuentes base están en la release 0.1, los paquetes más recientes en las siguientes. Los binarios oficiales proceden de los proyectos originales que figuran en el archivo de fuentes.

## Créditos

Diseñado y creado por **Alessandro Pisanu ("Aleps31")**, que construyó la base LFS y diseñó e integró todo el sistema. El código Python, C y shell se escribió y corrigió junto con Claude (Anthropic).

## Licencia

Copyright (C) 2026 Alessandro Pisanu ("Aleps31"). Código original: GPL-2.0 (ver `LICENSE` y `COPYRIGHT`). Quien copie, modifique o redistribuya Maginat debe mantener esta nota de copyright y el texto de la licencia, y publicar las fuentes. El nombre "Maginat", el logo y las claves de firma no están cubiertos por la licencia: una versión modificada debe usar otro nombre y no puede firmar actualizaciones para Maginat. Cada paquete conserva su propia licencia (ver `LICENZE.txt` en el sistema).

## Aviso

Maginat no está afiliada a los proyectos que incluye.
