#!/bin/bash
set -euo pipefail

export HOME=/home/desktop
export USER=desktop
PORT="${PORT:-10000}"
VNC_PASSWORD="${VNC_PASSWORD:-ChangeMe123}"

mkdir -p "$HOME/.vnc"
# VNC password is stored as a hash; change VNC_PASSWORD in Render environment variables.
printf '%s\n' "$VNC_PASSWORD" | tigervncpasswd -f > "$HOME/.vnc/passwd"
chmod 600 "$HOME/.vnc/passwd"

cat > "$HOME/.vnc/xstartup" <<'XSTART'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
exec dbus-launch --exit-with-session sh -c 'startxfce4 & sleep 4; wine explorer /desktop=Win7,1280x720'
XSTART
chmod 755 "$HOME/.vnc/xstartup"
chown -R desktop:desktop "$HOME/.vnc"

# VNC stays private inside the container; noVNC is the only public web port.
su - desktop -c 'tigervncserver :1 -geometry 1360x768 -depth 24 -localhost yes -SecurityTypes VncAuth -PasswordFile /home/desktop/.vnc/passwd'

# Render forwards HTTP/WebSocket traffic to PORT. Keep this process in foreground.
exec websockify --web=/usr/share/novnc 0.0.0.0:"$PORT" 127.0.0.1:5901
