#!/data/data/com.termux/files/usr/bin/bash

# ══════════════════════════════════════════
#   CLOUD PHONE — Restore Browser Backup
# ══════════════════════════════════════════

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

BACKUP_DIR="$HOME/cloudphone-backup"
CHROMIUM_PROFILE="$HOME/.config/chromium"

printf "\n${CYAN}"
printf "  ╔══════════════════════════════════════╗\n"
printf "  ║     CLOUD PHONE — Restore Backup     ║\n"
printf "  ╚══════════════════════════════════════╝\n"
printf "${NC}\n"

if [ ! -d "$BACKUP_DIR" ] || [ -z "$(ls -A "$BACKUP_DIR" 2>/dev/null)" ]; then
  printf "  ${RED}No backups found in $BACKUP_DIR${NC}\n\n"
  exit 1
fi

printf "  ${YELLOW}Available backups:${NC}\n\n"

# Build list of backups
i=0
for d in $(ls -dt "$BACKUP_DIR"/chromium-* 2>/dev/null); do
  i=$((i+1))
  SIZE=$(du -sh "$d" 2>/dev/null | cut -f1)
  NAME=$(basename "$d")
  printf "  ${CYAN}$i)${NC} $NAME  ($SIZE)\n"
  BACKUPS[$i]="$d"
done

if [ "$i" -eq 0 ]; then
  printf "  ${RED}No backups found.${NC}\n\n"
  exit 1
fi

echo ""
printf "  Choose backup to restore [1-$i]: "
read -r CHOICE

if [[ "$CHOICE" =~ ^[0-9]+$ ]] && [ "$CHOICE" -ge 1 ] && [ "$CHOICE" -le "$i" ]; then
  SELECTED="${BACKUPS[$CHOICE]}"
  echo ""
  printf "  ${YELLOW}Restoring: $(basename "$SELECTED")${NC}\n"

  pkill -f chromium 2>/dev/null
  sleep 1

  # Save current as emergency backup
  if [ -d "$CHROMIUM_PROFILE" ]; then
    mv "$CHROMIUM_PROFILE" "${CHROMIUM_PROFILE}.old.$(date +%s)"
    printf "  ${CYAN}→ Current profile saved as .old backup${NC}\n"
  fi

  cp -r "$SELECTED" "$CHROMIUM_PROFILE"
  printf "\n  ${GREEN}✔ Restored successfully!${NC}\n"
  printf "  ${CYAN}→ Run cloudphone.sh to start${NC}\n\n"
else
  printf "  ${RED}Invalid choice${NC}\n\n"
  exit 1
fi
