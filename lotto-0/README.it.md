# Maginat

Distribuzione Linux indipendente costruita da zero seguendo **Linux From Scratch 12.4** (init SysV, senza systemd), con il desktop **Xfce**.

**Ultima versione: [0.1.4](https://github.com/Aleps31/Maginat/releases/tag/v0.1.4)** · Sito: https://aleps31.github.io/Maginat/ · English: [README.md](README.md) · Español: [README.es.md](README.es.md)

## Stato

Maginat 0.1.4 è una release ufficiale di un progetto giovane (serie 0.x). È stata provata in macchine virtuali (sessione live e installazione); la sessione live ha girato anche su un Dell Vostro 15-3568 (grafica Intel). L'installatore non è ancora stato provato su ogni tipo di hardware: raccontaci come va nelle Discussions.

## Schermate

![Desktop](screenshots/desktop-0.1.4.png)
![Widget](screenshots/widget-0.1.4.png)
![Giochi](screenshots/giochi-0.1.4.png)
![Negozio](screenshots/negozio-0.1.4.png)
![Comandi Maginat](screenshots/comandi-0.1.4.png)
![Maginat USB](screenshots/usb-0.1.4.png)
![Printers](screenshots/stampanti-0.1.4.png)
![RAM (free -m)](screenshots/ram-free-0.1.4.png)
![Maginat 0.1.4 installata su un ASUS ET2011E (fastfetch)](screenshots/fastfetch-0.1.4.png)

## Cosa include

- Xfce con tema, cursori, barra in alto e dock personalizzati; 50 sfondi
- Mullvad Browser, LibreOffice, Tutanota Desktop, mtPaint, 7-Zip e Xarchiver (Thunderbird, Shotcut, OBS Studio, Pika Backup e molte altre app sono a un clic nel Negozio)
- Widget del desktop a scelta: orologio, calendario, meteo, monitor di sistema, batteria e rete, note
- Stampa e scansione: stampanti e scanner senza driver (USB e rete), più i driver HPLIP (solo stampa), brlaser (Brother) e splix (Samsung, Xerox, Dell, Lexmark, Toshiba), più Epson, foo2zjs (HP LaserJet 1018/1020/P1102 e altre) e circa 4300 profili Foomatic
- Wi-Fi, Bluetooth, audio e gestione energia; firewall attivo di default
- Accelerazione video (VA-API, VDPAU) e Vulkan su Intel, AMD e altre GPU supportate da Mesa
- Negozio Maginat (Flatpak/Flathub), Aggiorna Maginat, Comandi Maginat (i comandi `magi` più usati) e Maginat USB (scrive un'immagine ISO su una chiavetta USB)
- Giochi Ventuno e Poker
- Installatore grafico per BIOS e UEFI, con presentazione e barra di avanzamento vera: cancella un intero disco, usa una partizione esistente, usa lo spazio libero di un disco (non cancella nulla) o installa su una chiavetta USB che parte su qualsiasi PC; cifratura del disco facoltativa (LUKS2)
- Interfaccia in italiano, inglese e spagnolo

## Novità della 0.1.4

- **Kernel Linux 6.18.63** con il microcode della CPU (Intel e AMD) incorporato, così le CPU vengono aggiornate fin dal primo momento dell'avvio. I moduli sono firmati con la chiave di Maginat: funziona con il Secure Boot. Aggiunti i driver per le unità NPU (Intel ivpu, AMD amdxdna) e per la gestione energetica AMD PMF
- **Video e grafica**: Mesa 25.1.8 ricompilato con accelerazione video (VA-API, VDPAU) e Vulkan; driver video Intel iHD (da Broadwell in poi) e i965 (per le GPU Intel più vecchie)
- **Archivi compressi**: 7-Zip, Xarchiver e il menu "Crea archivio / Estrai qui" nel gestore file
- **Lettore di impronte digitali** (fprintd): c'è l'utilità "Lettore di impronte"; l'accesso con impronta è **spento di default**
- **Wi-Fi Broadcom** (driver proprietario `wl`): **spento di default**; si attiva solo su richiesta con l'utilità "Driver Wi-Fi Broadcom (wl)", che mostra prima la licenza
- **Tastiere cablate ASUS** (come quella dell'ASUS ET2011E) ora funzionano
- **50 sfondi** (erano 44)
- **Giochi** (Ventuno e Poker): carte con la grafica di un mazzo classico, con figure e simboli come nelle carte vere
- **Negozio**: nuove app da installare con un clic: Shotcut (editor video), OBS Studio (registrazione dello schermo) e Pika Backup (copie di sicurezza)
- **Nuovo aspetto** per la barra di avanzamento dell'installatore, **Maginat USB** e **Comandi Maginat**; widget del desktop senza quello dei collegamenti rapidi; schermate di avvio GRUB con un tema per ogni lingua
- **Scelta del disco più sicura**: l'installatore e Maginat USB non mostrano il disco da cui è partita la sessione live, così non si può cancellare per sbaglio
- ISO di circa 1,64 GB; RAM a riposo sotto i 600 MB su un portatile reale (sessione live)

## Download e installazione

Scarica la ISO dalla pagina [Releases](https://github.com/Aleps31/Maginat/releases), verifica lo SHA-256 (`sha256sum -c SHA256SUMS`), scrivila su una chiavetta USB (4 GB o più) e avvia. Requisiti: PC x86-64-v2 (processore del 2009 circa o più recente), 2 GB di RAM (consigliati 4 GB), almeno 20 GB di disco per installare.

| File | Note |
|---|---|
| maginat-0.1.4.iso | live + installer avviabile, circa 1,64 GB |
| maginat-sviluppo-0.1.4.tar.xz | strumenti di sviluppo, scaricati dal Negozio (non rinominare) |
| maginat-0.1.4-sources.tar | sorgenti dei pacchetti nuovi o cambiati, configurazione del kernel |
| SHA256SUMS | checksum |

SHA-256 della ISO: `e255892be352e74fd0cdebd65c6e1ff206c6a789b81ccf21cbcd1369f96ccb33`

Nella sessione live l'utente è `utente` e la password è `maginat` (serve solo per sbloccare lo schermo).

**Usi già la 0.1.3?** La 0.1.4 non si scarica da "Aggiorna Maginat": scarica la nuova ISO.

### Secure Boot

Maginat parte con il Secure Boot attivo. La prima volta su ogni computer bisogna registrare la chiave di Maginat (resta nel firmware e vale anche per il sistema installato):

1. Avvia la ISO. Un messaggio spiega cosa succede, poi compare una **schermata blu (MokManager)**: premi un tasto entro 10 secondi.
2. Scegli **Enroll key from disk**, seleziona `maginat-sb.cer`, poi **Continue**, **Yes**, **Reboot**.
3. Avvia di nuovo la ISO: ora parte normalmente.

Alternative: provarla in una macchina virtuale, oppure disattivare il Secure Boot nelle impostazioni del firmware. Se il tuo PC usa **BitLocker** o la cifratura del dispositivo, cambiare le impostazioni del Secure Boot può far chiedere la chiave di ripristino al prossimo avvio di Windows: tienila a portata di mano, oppure scegli la prima opzione.

## Menu di avvio

1. **Maginat 0.1.4**: avvio normale (apre la registrazione della chiave se serve)
2. **Con persistenza**: conserva i file sulla chiavetta (`sudo maginat-persistenza`)
3. **Grafica sicura**: per gli schermi che restano neri
4. **Compatibilità**: opzioni in più per hardware vecchio o particolare
5. **Impostazioni del firmware**: apre il setup UEFI (solo UEFI)

## Limiti noti

- Secure Boot: la chiave di Maginat va registrata una volta per computer. Il kernel gira in modalità lockdown: i moduli non firmati (per esempio i driver NVIDIA proprietari o i moduli host di VirtualBox) non si possono caricare e l'ibernazione non è disponibile
- Grafica: per le schede NVIDIA c'è solo il driver libero **nouveau** (il driver proprietario è previsto in una versione futura). Le webcam Intel IPU6 non sono supportate
- Cifratura del disco (LUKS2): se dimentichi la password e perdi la chiave di recupero i dati non si possono recuperare; `/boot` non è cifrata; per cifrare una partizione esistente serve una seconda partizione (almeno 512 MiB) sullo stesso disco per `/boot`
- La riduzione di una partizione (opzione 5 dell'installatore) è **sperimentale**: funziona su partizioni NTFS (Windows) ed ext2/3/4 e ne conserva i file, ma un'interruzione di corrente o un errore possono comunque far perdere dati, quindi fai prima una copia di sicurezza. Rifiuta BitLocker, Windows ibernato (avvio rapido) e file system con errori; in quei casi libera tu lo spazio dall'altro sistema (con BitLocker, sospendilo prima)
- La password del disco si scrive con il layout scelto durante l'installazione (27 layout, soprattutto europei); per altre tastiere (per esempio greca, cirillica, lituana, lettone, rumena) scegli US e scrivila come su una tastiera americana. Può contenere solo lettere senza accenti, cifre e simboli comuni
- Il driver Broadcom `wl` e l'accesso con impronta sono **spenti di default** e vanno attivati dall'utente; potrebbero non funzionare su ogni dispositivo, quindi le segnalazioni di compatibilità sono benvenute. Il driver `wl` è proprietario
- Installare accanto a un altro sistema modifica la tabella delle partizioni (la modalità spazio libero aggiunge soltanto partizioni): fai prima una copia dei dati importanti
- Alcune schede Wi-Fi Broadcom più vecchie richiedono un firmware non ridistribuibile (b43): Maginat avvisa quando manca e offre l'utilità **Firmware Wi-Fi Broadcom** (menu) per scaricarlo, che richiede un'altra connessione a Internet (Ethernet o tethering USB dal telefono)
- Gli aggiornamenti riguardano le app Flatpak, i pacchetti di sistema firmati e le nuove versioni di Maginat (senza nuova ISO); le impostazioni già salvate nella tua cartella personale (pannello, sfondo) non vengono cambiate da un aggiornamento di versione
- Alcune stampanti HP richiedono un plug-in proprietario di HP (non ridistribuibile): Maginat non lo contiene, ma l'utilità **Plug-in stampanti HP** (menu) lo scarica, ne controlla la firma e lo installa (serve Internet; non ancora provata con una stampante HP vera)
- Software sperimentale: non usarlo su macchine con dati senza copia di sicurezza

## Codice sorgente

Gli script di costruzione e la configurazione sono in `build/`, `system/` e nelle cartelle di ogni versione (`0.1.1/`, `0.1.2/`, `0.1.3/`, `0.1.4/`: script in `build/` e file in `overlay/`). Gli archivi dei sorgenti sono allegati a ogni release: i sorgenti di base nella release 0.1, i pacchetti più recenti in quelle successive. I binari ufficiali provengono dai progetti originali elencati nell'archivio dei sorgenti.

## Crediti

Progettato e creato da **Alessandro Pisanu ("Aleps31")**, che ha costruito la base LFS e ha progettato e integrato l'intero sistema. Il codice Python, C e shell è stato scritto e corretto insieme a Claude (Anthropic).

## Licenza

Copyright (C) 2026 Alessandro Pisanu ("Aleps31"). Codice originale: GPL-2.0 (vedi `LICENSE` e `COPYRIGHT`). Chi copia, modifica o ridistribuisce Maginat deve mantenere questa nota di copyright e il testo della licenza, e pubblicare i sorgenti. Il nome "Maginat", il logo e le chiavi di firma non sono coperti dalla licenza: una versione modificata deve usare un altro nome e non può firmare aggiornamenti per Maginat. Ogni pacchetto mantiene la propria licenza (vedi `LICENZE.txt` nel sistema).

## Avvertenza

Maginat non è affiliata ai progetti che include.
