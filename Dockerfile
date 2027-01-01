FROM debian:12-slim
ENV DEBIAN_FRONTEND=noninteractive
RUN dpkg --add-architecture i386 && apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates dbus-x11 xfce4 xfce4-terminal xterm \
    tigervnc-standalone-server tigervnc-common tigervnc-tools novnc websockify \
    wine wine32:i386 fonts-wine \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash desktop && mkdir -p /home/desktop/.vnc && chown -R desktop:desktop /home/desktop
COPY start.sh /usr/local/bin/start.sh
RUN chmod 755 /usr/local/bin/start.sh
ENV HOME=/home/desktop
EXPOSE 10000
CMD ["/usr/local/bin/start.sh"]
