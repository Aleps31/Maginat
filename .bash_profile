if [ "$(tty)" != /dev/tty1 ]; then return 0; fi
. /usr/share/maginat/i18n.sh
if [ -e /run/maginat-password-ok ]; then
  telinit 5
  sleep 120
fi
if grep -q 'maginat.diag' /proc/cmdline 2>/dev/null; then
  for giro in 1 2 3 4 5 6 7 8 9 10 11 12; do
    sleep 10
    clear
    echo "=== MAGINAT DIAGNOSI USB ($(uname -r)) - giro $giro/12 ==="
    echo "--- dispositivi di input:"
    grep -E 'Name=|Handlers=' /proc/bus/input/devices | head -16
    echo "--- dispositivi USB:"
    for d in /sys/bus/usb/devices/*; do
      [ -f "$d/idVendor" ] || continue
      echo "$(basename "$d") $(cat "$d/idVendor"):$(cat "$d/idProduct") $(cat "$d/speed")M $(cat "$d/product" 2>/dev/null)"
    done
    echo "--- interrupt:"
    grep -i -E 'uhci|ehci|ohci|xhci|i8042' /proc/interrupts
    echo "--- messaggi del kernel:"
    dmesg | grep -i -E 'usb [0-9]|uhci|ehci|hid|input:|keyboard' | tail -22
  done
fi
if ! grep -q 'maginat.menu' /proc/cmdline 2>/dev/null; then
  echo "utente:maginat" | chpasswd
  touch /run/maginat-password-ok
  telinit 5
  while :; do sleep 3600; done
fi
while :; do
  clear
  cat <<'B'

    __  __    _    ____ ___ _   _    _  _____ 
   |  \/  |  / \  / ___|_ _| \ | |  / \|_   _|
   | |\/| | / _ \| |  _ | ||  \| | / _ \ | |  
   | |  | |/ ___ \ |_| || || |\  |/ ___ \| |  
   |_|  |_/_/   \_\____|___|_| \_/_/   \_\_|  

B
  echo "        $(t 'Maginat 0.1.4')"
  echo
  echo "  $(t '1) Start the live desktop (try without installing)')"
  echo "  $(t '2) Install Maginat to disk (text mode, no desktop)')"
  echo
  read -r -p "  $(t 'Choice [1/2]: ')" S
  if [ "$S" = "1" ]; then
    echo
    while :; do
      read -rs -p "  $(t 'Choose a password: ')" P1; echo
      read -rs -p "  $(t 'Repeat the password: ')" P2; echo
      if [ "${#P1}" -ge 4 ] && [ "$P1" = "$P2" ]; then break; fi
      echo "  $(t 'Passwords differ or too short (minimum 4). Try again.')"
    done
    echo "root:$P1" | chpasswd
    echo "utente:$P1" | chpasswd
    touch /run/maginat-password-ok
    telinit 5
    sleep 120
  elif [ "$S" = "2" ]; then
    /usr/bin/maginat-installa
    echo
    read -r -p "  $(t 'Press Enter to restart')" X
    reboot
    sleep 120
  fi
done
