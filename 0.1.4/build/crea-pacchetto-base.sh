#!/bin/bash
# Maginat - Copyright (C) 2026 Alessandro Pisanu ("Aleps31") - GPL-2.0 (see /usr/share/licenses/COPYRIGHT)
# Crea il pacchetto "maginat-base": la parte Maginat del sistema (script, temi, configurazioni, icone...)
# presa dall'immagine, con l'elenco dei file dato dall'overlay.
#
#   crea-pacchetto-base.sh --anteprima            mostra cosa entrerebbe nel pacchetto (non cambia nulla)
#   crea-pacchetto-base.sh --registra             registra maginat-base nell'immagine e nell'overlay (da fare una volta per release)
#   crea-pacchetto-base.sh VERSIONE               crea maginat-base-VERSIONE.mpkg.tar.xz nella cartella corrente
#   crea-pacchetto-base.sh --prova VERSIONE       come sopra, ma con piccole modifiche finte per provare l'aggiornamento
OV=${OV:-/root/magi-overlay}
R=${R:-/mnt/lfs}
Q=$(cd "$(dirname "$0")" && pwd)
ESC="$Q/base-escludi.txt"; CNF="$Q/base-conf.txt"; POSTF="$Q/base-post.sh"
W=$(mktemp -d) || exit 1
trap 'rm -rf "$W"' EXIT
fail() { echo "ERRORE: $*"; exit 1; }
[ "$(id -u)" -eq 0 ] || fail "serve root (usa: sudo -i)"
[ ! -d /sources ] || fail "sei dentro la chroot: esci con exit"
[ -d "$OV" ] || fail "manca l'overlay $OV"
[ -d "$R/usr" ] || fail "l'immagine non e montata in $R (mount -o loop /root/lfs.img $R)"
for f in "$ESC" "$CNF" "$POSTF" "$Q/magi-pkg"; do [ -f "$f" ] || fail "manca $f"; done

hash_di() {
  if [ -L "$1" ]; then printf 'L:%s' "$(readlink "$1")" | sha256sum | cut -d' ' -f1
  elif [ -f "$1" ]; then sha256sum < "$1" | cut -d' ' -f1
  else echo -; fi
}
corrisponde() { # $1 percorso relativo, $2 file di modelli
  local g
  while IFS= read -r g; do
    case "$g" in ''|'#'*) continue;; esac
    case "$1" in $g) return 0;; esac
  done < "$2"
  return 1
}
# file di configurazione protetti: modelli di base-conf.txt; le righe che iniziano con ! sono eccezioni
conf_file() {
  local g r=1
  while IFS= read -r g; do
    case "$g" in
      ''|'#'*) continue;;
      '!'*) case "$1" in ${g#!}) return 1;; esac;;
      *) case "$1" in $g) r=0;; esac;;
    esac
  done < "$CNF"
  return $r
}
# elenco dei file (e collegamenti) dell'overlay che entrano nel pacchetto
elenco() {
  local p
  ( cd "$OV" && find . \( -type f -o -type l \) -print | sed 's#^\./##' | LC_ALL=C sort ) > "$W/tutti"
  : > "$W/lista"; : > "$W/scartati"; : > "$W/copie"
  while IFS= read -r p; do
    case "$p" in *.prima-*|*.orig|*~|*.bak|*.nuovo-*) printf '%s\n' "$p" >> "$W/copie"; continue;; esac
    if corrisponde "$p" "$ESC"; then printf '%s\n' "$p" >> "$W/scartati"; else printf '%s\n' "$p" >> "$W/lista"; fi
  done < "$W/tutti"
}
# confronta overlay e immagine; scrive $W/diversi e $W/mancanti
confronta() {
  local p
  : > "$W/diversi"; : > "$W/mancanti"
  while IFS= read -r p; do
    if [ ! -e "$R/$p" ] && [ ! -L "$R/$p" ]; then printf '%s\n' "$p" >> "$W/mancanti"; continue; fi
    if [ "$(hash_di "$OV/$p")" != "$(hash_di "$R/$p")" ]; then printf '%s\n' "$p" >> "$W/diversi"; fi
  done < "$W/lista"
  grep -vxFf "$W/mancanti" "$W/lista" > "$W/lista.ok" 2>/dev/null || cp "$W/lista" "$W/lista.ok"
}
riepilogo() {
  local nc
  nc=0; while IFS= read -r p; do conf_file "$p" && nc=$((nc+1)); done < "$W/lista.ok"
  echo "Overlay: $(wc -l < "$W/tutti") file; nel pacchetto: $(wc -l < "$W/lista.ok"); esclusi: $(wc -l < "$W/scartati"); copie di backup ignorate: $(wc -l < "$W/copie")"
  echo "File di configurazione protetti (.CONF): $nc"
  echo "Dimensione dei file: $(cd "$R" && tar -cf - --no-recursion -T "$W/lista.ok" 2>/dev/null | wc -c | awk '{printf "%.1f MB", $1/1048576}')"
  if [ -s "$W/copie" ]; then echo; echo "Copie di backup nell'overlay (ignorate, ma forse da spostare):"; sed 's/^/  /' "$W/copie" | head -20; fi
  if [ -s "$W/mancanti" ]; then echo; echo "ATTENZIONE: nell'overlay ma NON nell'immagine (non entrano nel pacchetto):"; sed 's/^/  /' "$W/mancanti" | head -30; fi
  if [ -s "$W/diversi" ]; then echo; echo "ATTENZIONE: diversi tra overlay e immagine (nel pacchetto va la versione dell'immagine):"; sed 's/^/  /' "$W/diversi" | head -30; fi
}
versione_immagine() { sed -n 's/^VERSION="\(.*\)"/\1/p' "$R/etc/os-release"; }

registra() {
  local V base D p h
  V=$(versione_immagine); [ -n "$V" ] || fail "versione non trovata in $R/etc/os-release"
  for base in "$R" "$OV"; do
    D="$base/var/lib/magi-pkg/maginat-base"
    mkdir -p "$D" || fail "non riesco a creare $D"
    sed 's#^#/#' "$W/lista.ok" > "$D/files"
    sed 's#^#/#; s#/[^/]*$##' "$W/lista.ok" | sort -u | grep -v '^$' > "$D/dirs"
    : > "$D/conf"
    while IFS= read -r p; do
      conf_file "$p" || continue
      printf '%s /%s\n' "$(hash_di "$R/$p")" "$p" >> "$D/conf"
    done < "$W/lista.ok"
    printf 'nome=maginat-base\nversione=%s\ndata=%s\nfile=%s\n' "$V" "$(date +%F)" "$(wc -l < "$D/files")" > "$D/info"
    echo "Registrato maginat-base $V in $D ($(wc -l < "$D/files") file, $(wc -l < "$D/conf") di configurazione)"
  done
  # i file ora appartengono a maginat-base: tolti dall'elenco di magi-base, altrimenti un aggiornamento non potrebbe mai cancellarli
  local MB="$R/var/lib/magi-pkg/magi-base/files" BK=/root/backup-base-013
  if [ -f "$MB" ]; then
    mkdir -p "$BK" && [ -f "$BK/magi-base.files" ] || cp -p "$MB" "$BK/magi-base.files" || fail "backup di magi-base non riuscito"
    sed 's#^#/#' "$W/lista.ok" > "$W/assoluti"
    grep -vxFf "$W/assoluti" "$MB" > "$W/mb.nuovo"
    echo "magi-base: $(wc -l < "$MB") -> $(wc -l < "$W/mb.nuovo") file (backup in $BK/magi-base.files)"
    cp "$W/mb.nuovo" "$MB"
  else
    echo "magi-base non c'e in $R/var/lib/magi-pkg (niente da spostare)"
  fi
}

crea() {
  local V=$1 prova=$2 S p x OUTD
  [[ "$V" =~ ^[0-9][0-9A-Za-z._+-]*$ ]] || fail "versione non valida: $V"
  [ -s "$W/diversi" ] && echo "Nota: ci sono file diversi tra overlay e immagine (vedi sopra): si usa quella dell'immagine."
  S="$W/pacchetto"; mkdir -p "$S"
  ( cd "$R" && tar --numeric-owner -cf - --no-recursion -T "$W/lista.ok" ) | tar -C "$S" -xpf - || fail "copia dei file non riuscita"
  local OLDV; OLDV=$(versione_immagine)
  if [ -n "$prova" ]; then
    echo "PROVA: modifiche finte (versione $OLDV -> $V)"
    for x in etc/os-release etc/lsb-release etc/lfs-release etc/issue; do
      [ -f "$S/$x" ] && sed -i "s/$(printf '%s' "$OLDV" | sed 's/[.]/\\./g')/$V/g" "$S/$x"
    done
    mkdir -p "$S/usr/share/maginat"
    echo "pacchetto di prova $V" > "$S/usr/share/maginat/PROVA-BASE.txt"
    # un file di configurazione finto, per vedere la protezione
    for x in etc/chrony.conf etc/nftables.conf etc/profile; do
      if [ -f "$S/$x" ]; then echo "# prova-base-$V" >> "$S/$x"; echo "PROVA: modificato $x"; break; fi
    done
  else
    [ "$V" = "$OLDV" ] || echo "ATTENZIONE: la versione del pacchetto ($V) non e quella dell'immagine ($OLDV): os-release non cambia"
  fi
  : > "$W/conf.abs"
  while IFS= read -r p; do
    conf_file "$p" && printf '/%s\n' "$p" | sed 's/[][*?\\]/\\&/g' >> "$W/conf.abs"
  done < "$W/lista.ok"
  OUTD=${OUT:-$PWD}; mkdir -p "$OUTD" || fail "non riesco a creare $OUTD"
  ( cd "$OUTD" && rm -f "maginat-base-$V.mpkg.tar.xz" && POST="$POSTF" CONF="$W/conf.abs" MAGI_ROOT= bash "$Q/magi-pkg" crea maginat-base "$V" "$S" ) || fail "creazione del pacchetto non riuscita"
  ls -l "$OUTD/maginat-base-$V.mpkg.tar.xz"
  sha256sum "$OUTD/maginat-base-$V.mpkg.tar.xz"
}

elenco
confronta
case "$1" in
  --anteprima) riepilogo ;;
  --registra) riepilogo; echo; registra ;;
  --prova) [ -n "$2" ] || fail "uso: crea-pacchetto-base.sh --prova VERSIONE"; riepilogo; echo; crea "$2" 1 ;;
  ''|-*) echo "Uso: crea-pacchetto-base.sh --anteprima | --registra | VERSIONE | --prova VERSIONE"; exit 1 ;;
  *) riepilogo; echo; crea "$1" "" ;;
esac
