# MetaTrader 5 under Wine with a noVNC web interface.
# MT5 build >= 6230 refuses Wine < 10 ("A debugger has been found running in your system"),
# so this image uses Ubuntu 24.04 + WineHQ stable instead of msjpq/wine-vnc:bionic (Wine 8.5).
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV WINEPREFIX=/config/.wine
ENV WINEDEBUG=-all
ENV DISPLAY=:0
ENV SCR_WIDTH=1600
ENV SCR_HEIGHT=900

RUN dpkg --add-architecture i386 && apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates wget gnupg cabextract winbind \
    supervisor xvfb xauth xdotool scrot x11-utils \
    tigervnc-standalone-server novnc python3-websockify openbox \
  && mkdir -pm755 /etc/apt/keyrings \
  && wget -qO /etc/apt/keyrings/winehq-archive.key https://dl.winehq.org/wine-builds/winehq.key \
  && wget -qNP /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/ubuntu/dists/noble/winehq-noble.sources \
  && apt-get update && apt-get install -y --install-recommends winehq-stable \
  && ln -sf vnc.html /usr/share/novnc/index.html \
  && rm -rf /var/lib/apt/lists/*

# Persisted wine prefix
RUN mkdir -p /config/.wine

# Create presets directory
RUN mkdir -p /home/presets

COPY ./mt5/supervisord.conf /etc/supervisor/conf.d/supervisord.conf

# MT5 installer (broker) dentro immagine
COPY ./mt5/mt5setup.exe /root/mt5setup.exe

# Entrypoint install-on-first-run (senza python)
COPY ./mt5/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

COPY ./mt5/run_mt5.sh /run_mt5.sh
RUN chmod +x /run_mt5.sh

EXPOSE 5900 8080
CMD ["/entrypoint.sh"]
