#!/usr/bin/env bash
# Wrapper che avvia MT5 e lo chiude in modo pulito su SIGTERM,
# dando tempo di salvare profili/chart prima dello shutdown del container.

export WINEPREFIX=/config/.wine
export WINEDEBUG=-all
export DISPLAY=:0
export WINEDLLOVERRIDES="mscoree,mshtml="

MT5_EXE="$WINEPREFIX/drive_c/Program Files/MetaTrader 5/terminal64.exe"
MT5_PROFILE="${MT5_PROFILE:-Default}"

# Defensive fix for Wine prefixes missing bcryptprimitives.dll.
if [ -d "$WINEPREFIX/drive_c/windows/system32" ] \
  && [ ! -e "$WINEPREFIX/drive_c/windows/system32/bcryptprimitives.dll" ] \
  && [ -e "$WINEPREFIX/drive_c/windows/system32/bcrypt.dll" ]; then
  ln -s bcrypt.dll "$WINEPREFIX/drive_c/windows/system32/bcryptprimitives.dll" || true
fi

# Wait for the VNC X server (started by supervisord) before launching MT5.
for i in $(seq 1 30); do xdpyinfo -display "$DISPLAY" >/dev/null 2>&1 && break; sleep 1; done

echo "[run_mt5] Starting MT5 with profile: $MT5_PROFILE"
wine "$MT5_EXE" "/profile:$MT5_PROFILE" &
MT5_PID=$!

graceful_shutdown() {
    echo "[run_mt5] SIGTERM received — closing MT5 gracefully..."
    wine cmd /c taskkill /IM terminal64.exe 2>/dev/null || true
    # Attendi fino a 25 secondi che MT5 salvi e esca
    for i in $(seq 1 25); do
        kill -0 $MT5_PID 2>/dev/null || break
        sleep 1
    done
    echo "[run_mt5] MT5 closed."
}

trap graceful_shutdown TERM INT

wait $MT5_PID
