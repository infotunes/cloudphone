#!/data/data/com.termux/files/usr/bin/bash

# ╔══════════════════════════════════════════════════════╗
# ║         CLOUD PHONE — Termux Android Edition         ║
# ║   Full browser in the cloud, shareable via link      ║
# ╚══════════════════════════════════════════════════════╝

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

LOG="$HOME/.cloudphone.log"
CHROMIUM_PROFILE="$HOME/.config/chromium"
BACKUP_DIR="$HOME/cloudphone-backup"

print_banner() {
  clear
  printf "${CYAN}${BOLD}"
  printf "\n  ╔══════════════════════════════════════════╗\n"
  printf   "  ║          ☁  CLOUD PHONE  ☁              ║\n"
  printf   "  ║   Termux Android — Share via link        ║\n"
  printf   "  ╚══════════════════════════════════════════╝\n"
  printf "${NC}\n"
  printf "  ${CYAN}Log: $LOG${NC}\n\n"
}

step() { printf "\n${YELLOW}${BOLD}[$1/6] $2${NC}\n"; }
ok()   { printf "  ${GREEN}✔ $1${NC}\n"; }
err()  { printf "  ${RED}✘ $1${NC}\n"; }
info() { printf "  ${CYAN}→ $1${NC}\n"; }

# ─────────────────────────────────────────────
# STEP 1: Install packages
# ─────────────────────────────────────────────
install_packages() {
  step 1 "Installing required packages..."

  info "Updating Termux packages..."
  pkg update -y >> "$LOG" 2>&1
  pkg upgrade -y >> "$LOG" 2>&1

  # Add x11 repo for desktop/VNC packages
  if [ ! -f "$PREFIX/etc/apt/sources.list.d/x11.list" ]; then
    info "Adding x11 repository..."
    pkg install x11-repo -y >> "$LOG" 2>&1
    pkg update -y >> "$LOG" 2>&1
  fi

  # Core packages
  PACKAGES=(
    "tigervnc"
    "openbox"
    "chromium"
    "python"
    "openssh"
    "dbus"
    "xfce4"
    "xfce4-terminal"
    "wget"
  )

  for p in "${PACKAGES[@]}"; do
    if ! dpkg -l "$p" 2>/dev/null | grep -q "^ii"; then
      info "Installing $p..."
      pkg install "$p" -y >> "$LOG" 2>&1
    fi
  done

  # websockify via pip (works reliably on Termux)
  if ! command -v websockify >/dev/null 2>&1; then
    info "Installing websockify..."
    pip install websockify >> "$LOG" 2>&1
  fi

  # ngrok for tunneling
  if ! command -v ngrok >/dev/null 2>&1; then
    info "Installing ngrok..."
    pkg install ngrok -y >> "$LOG" 2>&1
  fi

  ok "All packages installed"
}

# ─────────────────────────────────────────────
# STEP 2: Configure Chromium
# ─────────────────────────────────────────────
configure_chromium() {
  step 2 "Configuring Chromium (passwords, sessions, history)..."

  mkdir -p "$CHROMIUM_PROFILE/Default"
  PREFS="$CHROMIUM_PROFILE/Default/Preferences"

  if [ ! -f "$PREFS" ]; then
    cat > "$PREFS" << 'PREFS'
{
  "browser": {
    "check_default_browser": false,
    "show_home_button": true
  },
  "credentials_enable_service": true,
  "profile": {
    "password_manager_enabled": true,
    "default_content_setting_values": {
      "cookies": 1
    },
    "exit_type": "Normal",
    "exited_cleanly": true
  },
  "session": {
    "restore_on_startup": 1,
    "startup_urls": ["https://www.google.com"]
  },
  "privacy": {
    "clear_on_exit": false
  },
  "download": {
    "default_directory": "/data/data/com.termux/files/home/Downloads",
    "prompt_for_download": false
  }
}
PREFS
    ok "Chromium preferences created"
  else
    ok "Chromium config exists — your saved data is kept"
  fi

  # Local State file
  LOCAL_STATE="$CHROMIUM_PROFILE/Local State"
  if [ ! -f "$LOCAL_STATE" ]; then
    cat > "$LOCAL_STATE" << 'LS'
{
  "os_crypt": {
    "audit_enabled": true
  },
  "profile": {
    "info_cache": {
      "Default": {
        "name": "Cloud Phone User"
      }
    },
    "last_used": "Default"
  }
}
LS
  fi

  mkdir -p "$HOME/Downloads"
  ok "Downloads folder ready: ~/Downloads"
}

# ─────────────────────────────────────────────
# STEP 3: Set up VNC
# ─────────────────────────────────────────────
setup_vnc() {
  step 3 "Setting up VNC..."

  mkdir -p "$HOME/.vnc"

  # Set password
  if [ ! -f "$HOME/.vnc/passwd" ]; then
    printf "\n  ${CYAN}Set a VNC password — people enter this when they open your link:${NC}\n\n"
    vncpasswd
  else
    ok "VNC password already set (run vncpasswd to change it)"
  fi

  # xstartup — launches XFCE desktop + Chromium
  cat > "$HOME/.vnc/xstartup" << 'XSTART'
#!/data/data/com.termux/files/usr/bin/bash
export DISPLAY=:1
export XDG_RUNTIME_DIR="$TMPDIR"
unset DBUS_SESSION_BUS_ADDRESS

# Start desktop
dbus-launch --exit-with-session startxfce4 &

# Wait for desktop then launch Chromium
sleep 4
chromium \
  --no-sandbox \
  --disable-gpu \
  --no-first-run \
  --disable-infobars \
  --start-maximized \
  --password-store=basic \
  --restore-last-session \
  &
XSTART
  chmod +x "$HOME/.vnc/xstartup"

  ok "VNC configured"
}

# ─────────────────────────────────────────────
# STEP 4: Configure XFCE desktop
# ─────────────────────────────────────────────
setup_desktop() {
  step 4 "Configuring desktop..."

  mkdir -p "$HOME/.config/autostart"
  mkdir -p "$HOME/.config/xfce4/xfconf/xfce-perchannel-xml"

  # Chromium autostart entry
  cat > "$HOME/.config/autostart/chromium.desktop" << 'DESK'
[Desktop Entry]
Type=Application
Name=Chromium
Exec=chromium --no-sandbox --disable-gpu --no-first-run --start-maximized --password-store=basic --restore-last-session
Hidden=false
X-GNOME-Autostart-enabled=true
DESK

  ok "Desktop configured"
}

# ─────────────────────────────────────────────
# STEP 5: Start VNC + noVNC
# ─────────────────────────────────────────────
start_server() {
  step 5 "Starting VNC server and noVNC..."

  # Find vncserver binary
  VNCSERVER=""
  for loc in \
    "$PREFIX/bin/vncserver" \
    "$PREFIX/bin/Xvnc" \
    "$(command -v vncserver 2>/dev/null)"; do
    [ -x "$loc" ] && VNCSERVER="$loc" && break
  done

  if [ -z "$VNCSERVER" ]; then
    err "vncserver not found. Run: pkg install tigervnc"
    exit 1
  fi

  # Kill old sessions cleanly
  "$VNCSERVER" -kill :1 2>/dev/null
  pkill -f Xvnc      2>/dev/null
  pkill -f Xtigervnc 2>/dev/null
  pkill -f websockify 2>/dev/null
  rm -f /tmp/.X1-lock /tmp/.X11-unix/X1 2>/dev/null
  sleep 1

  # Start VNC server
  info "Starting VNC server on display :1..."
  "$VNCSERVER" :1 \
    -geometry 1280x720 \
    -depth 24 \
    -localhost \
    -xstartup "$HOME/.vnc/xstartup" \
    >> "$LOG" 2>&1
  sleep 4

  # Verify VNC is running
  if pgrep -f "Xvnc\|Xtigervnc" > /dev/null 2>&1; then
    ok "VNC server running on display :1 (port 5901)"
  else
    err "VNC failed to start. Last log lines:"
    tail -15 "$HOME/.vnc/"*":1.log" 2>/dev/null || tail -15 "$LOG"
    exit 1
  fi

  # Find noVNC web files
  NOVNC_WEB=""
  for loc in \
    "$PREFIX/share/novnc" \
    "$PREFIX/opt/novnc" \
    "$HOME/novnc"; do
    [ -f "$loc/vnc.html" ] && NOVNC_WEB="$loc" && break
  done

  # Download noVNC if not found
  if [ -z "$NOVNC_WEB" ]; then
    info "Downloading noVNC web files..."
    mkdir -p "$HOME/novnc"
    wget -q --timeout=30 \
      "https://github.com/novnc/noVNC/archive/refs/heads/master.tar.gz" \
      -O /tmp/novnc.tar.gz >> "$LOG" 2>&1
    tar xzf /tmp/novnc.tar.gz -C /tmp >> "$LOG" 2>&1
    cp -r /tmp/noVNC-master/. "$HOME/novnc/"
    rm -rf /tmp/novnc.tar.gz /tmp/noVNC-master
    NOVNC_WEB="$HOME/novnc"
  fi

  # Start noVNC websocket bridge
  info "Starting noVNC on port 6080..."
  websockify \
    --web "$NOVNC_WEB" \
    --heartbeat 30 \
    6080 localhost:5901 >> "$LOG" 2>&1 &
  sleep 2

  if pgrep -f websockify > /dev/null 2>&1; then
    ok "noVNC running on port 6080"
  else
    err "noVNC failed to start. Log:"
    tail -10 "$LOG"
    exit 1
  fi
}

# ─────────────────────────────────────────────
# STEP 6: Create shareable link
# ─────────────────────────────────────────────
create_link() {
  step 6 "Creating your shareable link..."
  echo ""

  printf "  ${BOLD}Choose tunnel method:${NC}\n"
  printf "  ${CYAN}1)${NC} ngrok  — reliable, free account for fixed link\n"
  printf "  ${CYAN}2)${NC} serveo — no account needed, instant link\n\n"
  printf "  Enter 1 or 2 [default: 1]: "
  read -r CHOICE
  CHOICE=${CHOICE:-1}

  echo ""
  printf "${GREEN}${BOLD}"
  printf "  ╔══════════════════════════════════════════════════╗\n"
  printf "  ║  Your cloud phone link appears below            ║\n"
  printf "  ║  Anyone can open it in their browser            ║\n"
  printf "  ║  They need your VNC password to connect         ║\n"
  printf "  ║  Press Ctrl+C to stop sharing                   ║\n"
  printf "  ╚══════════════════════════════════════════════════╝\n"
  printf "${NC}\n"

  if [ "$CHOICE" = "2" ]; then
    info "Starting serveo tunnel..."
    ssh -o StrictHostKeyChecking=no \
        -o ServerAliveInterval=30 \
        -o ExitOnForwardFailure=yes \
        -R 80:localhost:6080 serveo.net
  else
    info "Starting ngrok..."
    printf "  ${CYAN}For a permanent fixed link run:${NC}\n"
    printf "  ${CYAN}ngrok config add-authtoken YOUR_TOKEN${NC}\n\n"
    ngrok http 6080
  fi
}

# ─────────────────────────────────────────────
# AUTO BACKUP
# ─────────────────────────────────────────────
auto_backup() {
  if [ -d "$CHROMIUM_PROFILE" ]; then
    mkdir -p "$BACKUP_DIR"
    cp -r "$CHROMIUM_PROFILE" \
      "$BACKUP_DIR/chromium-$(date +%F)" 2>/dev/null
    # Keep last 3 backups only
    ls -dt "$BACKUP_DIR"/chromium-* 2>/dev/null \
      | tail -n +4 | xargs rm -rf 2>/dev/null
  fi
}

# ─────────────────────────────────────────────
# MAIN
# ─────────────────────────────────────────────
main() {
  > "$LOG"
  print_banner

  install_packages
  configure_chromium
  setup_vnc
  setup_desktop
  auto_backup
  start_server
  create_link
}

main
