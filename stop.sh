#!/data/data/com.termux/files/usr/bin/bash

# ══════════════════════════════════════════
#   CLOUD PHONE — Stop All Services
# ══════════════════════════════════════════

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

printf "\n${YELLOW}  Stopping Cloud Phone...${NC}\n\n"

# Find and kill vncserver
for loc in \
  "$PREFIX/bin/vncserver" \
  "$(command -v vncserver 2>/dev/null)"; do
  [ -x "$loc" ] && "$loc" -kill :1 2>/dev/null && break
done

pkill -f Xvnc       2>/dev/null && printf "  ${GREEN}✔ VNC stopped${NC}\n"
pkill -f Xtigervnc  2>/dev/null
pkill -f websockify 2>/dev/null && printf "  ${GREEN}✔ noVNC stopped${NC}\n"
pkill -f ngrok      2>/dev/null && printf "  ${GREEN}✔ ngrok stopped${NC}\n"
pkill -f "ssh.*serveo" 2>/dev/null && printf "  ${GREEN}✔ serveo stopped${NC}\n"
pkill -f chromium   2>/dev/null && printf "  ${GREEN}✔ Chromium stopped${NC}\n"

rm -f /tmp/.X1-lock /tmp/.X11-unix/X1 2>/dev/null

printf "\n  ${GREEN}All stopped. Your browser data is saved.${NC}\n\n"
