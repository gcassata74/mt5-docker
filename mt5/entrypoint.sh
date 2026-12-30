#!/usr/bin/env bash
set -euo pipefail

export WINEPREFIX=/config/.wine
export WINEDEBUG=-all

MT5_EXE="$WINEPREFIX/drive_c/Program Files/MetaTrader 5/terminal64.exe"
INSTALLER="/root/mt5setup.exe"

if [ ! -d "$WINEPREFIX" ]; then
  mkdir -p "$WINEPREFIX"
  wineboot -u || true
fi

# Some Wine builds miss bcryptprimitives.dll; MT5 exits with code 53 without it.
ensure_bcryptprimitives() {
  local sys32="$WINEPREFIX/drive_c/windows/system32"
  local wow64="$WINEPREFIX/drive_c/windows/syswow64"

  if [ -d "$sys32" ] && [ ! -e "$sys32/bcryptprimitives.dll" ] && [ -e "$sys32/bcrypt.dll" ]; then
    ln -s bcrypt.dll "$sys32/bcryptprimitives.dll"
    echo "[entrypoint] linked $sys32/bcryptprimitives.dll -> bcrypt.dll"
  fi

  if [ -d "$wow64" ] && [ ! -e "$wow64/bcryptprimitives.dll" ] && [ -e "$wow64/bcrypt.dll" ]; then
    ln -s bcrypt.dll "$wow64/bcryptprimitives.dll"
    echo "[entrypoint] linked $wow64/bcryptprimitives.dll -> bcrypt.dll"
  fi
}

if [ ! -f "$MT5_EXE" ]; then
  echo "[entrypoint] MT5 not found, installing (may need manual via VNC)..."
  timeout 600 xvfb-run -a wine "$INSTALLER" /auto || true
  ensure_bcryptprimitives
  if [ ! -f "$MT5_EXE" ]; then
    echo "[entrypoint] MT5 still not detected. Open VNC and run:"
    echo "  wine C:\\\\mt5setup.exe"
  fi
else
  echo "[entrypoint] MT5 already installed."
  ensure_bcryptprimitives
fi

exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
