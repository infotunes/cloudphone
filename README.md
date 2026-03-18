# ☁ Cloud Phone — Termux Android Edition

Run a full Chromium browser on your Android phone and share it with anyone via a single link. Everything persists — history, passwords, cookies, sessions — even when the link changes.

---

## Requirements

- Android phone
- **Termux from F-Droid** — do NOT use the Play Store version
  - Download F-Droid: https://f-droid.org
  - Search Termux inside F-Droid and install it

---

## Install (one time only)

Open Termux and run:

```bash
termux-setup-storage
pkg update && pkg upgrade -y
pkg install git -y
git clone https://github.com/YOUR_USERNAME/cloudphone.git
cd cloudphone
chmod +x *.sh
bash cloudphone.sh
```

---

## Start the cloud phone

```bash
cd cloudphone
bash cloudphone.sh
```

---

## Scripts

| Script | What it does |
|---|---|
| `cloudphone.sh` | Start everything — installs, configures, launches, gives you the link |
| `stop.sh` | Stop all services cleanly |
| `restore.sh` | Restore a previous browser backup |

---

## What gets saved (persists forever)

All browser data is stored on your phone at `~/.config/chromium/` and survives link changes, restarts, and everything else.

| Data | Where it's stored |
|---|---|
| Browsing history | `~/.config/chromium/Default/History` |
| Saved passwords | `~/.config/chromium/Default/Login Data` |
| Cookies / sessions | `~/.config/chromium/Default/Cookies` |
| Bookmarks | `~/.config/chromium/Default/Bookmarks` |
| Downloads | `~/Downloads/` |

---

## Enable password saving in Chromium

Once connected via the link:

1. Open `chrome://settings/passwords`
2. Turn **Offer to save passwords** ON
3. Turn **Auto Sign-in** ON

Passwords are saved permanently and restored every session.

---

## Stay logged in (don't clear cookies)

1. Open `chrome://settings`
2. Go to **Privacy and security → Cookies**
3. Make sure **Clear cookies when closing** is OFF

---

## Get a permanent fixed link

By default ngrok gives a new link every restart. For a permanent link:

1. Sign up free at https://ngrok.com
2. Copy your authtoken from the dashboard
3. Run once in Termux:

```bash
ngrok config add-authtoken YOUR_TOKEN_HERE
```

Now your link is always the same.

---

## Keep it running with screen off

Run this before starting:

```bash
termux-wake-lock
```

---

## Auto start on phone boot

Install **Termux:Boot** from F-Droid, then:

```bash
mkdir -p ~/.termux/boot
cat > ~/.termux/boot/cloudphone.sh << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
cd ~/cloudphone
bash cloudphone.sh
EOF
chmod +x ~/.termux/boot/cloudphone.sh
```

---

## Troubleshooting

**VNC won't start**
```bash
vncserver -kill :1
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
bash cloudphone.sh
```

**Change VNC password**
```bash
vncpasswd
```

**Check logs**
```bash
cat ~/.cloudphone.log
cat ~/.vnc/*:1.log
```

**Reset browser settings only (keeps your data)**
```bash
rm ~/.config/chromium/Default/Preferences
bash cloudphone.sh
```

**Full browser reset (deletes everything)**
```bash
rm -rf ~/.config/chromium
bash cloudphone.sh
```

---

## Update

```bash
cd cloudphone
git pull
bash cloudphone.sh
```

---

## File structure

```
cloudphone/
├── cloudphone.sh   ← Run this to start
├── stop.sh         ← Stop everything
├── restore.sh      ← Restore a backup
└── README.md       ← This file
```
