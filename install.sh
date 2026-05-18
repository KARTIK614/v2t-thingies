#!/bin/bash

# ==============================================================================
# V2T Native & System Shortcut Master Installer
# This script automates the installation of Voice-to-Text, AI Search, 
# Clipboard History (Win+Z), and Trackpad Gestures.
# ==============================================================================

set -e # Exit on error

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 Starting Master Installation...${NC}"

# 1. System Dependencies
echo -e "\n${GREEN}[1/5] Installing system dependencies...${NC}"
sudo apt update
sudo apt install -y xdotool copyq touchegg pulseaudio-utils libcanberra-gtk-module nodejs npm gnome-shell-extension-manager

# 2. Local Project Setup
echo -e "\n${GREEN}[2/5] Setting up project files...${NC}"
TARGET_DIR="$HOME/v2t-native"
mkdir -p "$TARGET_DIR"
cp bin/* "$TARGET_DIR/"
cd "$TARGET_DIR"
npm init -y
npm install puppeteer-core
chmod +x *.sh

# 3. Systemd Services (Persistence)
echo -e "\n${GREEN}[3/5] Installing systemd services...${NC}"
SERVICE_DIR="$HOME/.config/systemd/user"
mkdir -p "$SERVICE_DIR"
cp "$HOME/v2t-native-bundle/services/"*.service "$SERVICE_DIR/"
systemctl --user daemon-reload
systemctl --user enable v2t-bridge.service v2t-search.service
systemctl --user restart v2t-bridge.service

# 4. GNOME Shortcuts Configuration
echo -e "\n${GREEN}[4/5] Configuring GNOME shortcuts...${NC}"
PATH_PREFIX="/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings"

# Helper to set custom binding
set_binding() {
    local index=$1
    local name=$2
    local command=$3
    local binding=$4
    local path="$PATH_PREFIX/custom$index/"
    
    gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$path name "$name"
    gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$path command "$command"
    gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:$path binding "$binding"
}

set_binding 0 "Voice to Text" "$TARGET_DIR/v2t-toggle.sh" "<Control>F1"
set_binding 1 "AI Voice Search" "$TARGET_DIR/search-toggle.sh" "<Control><Alt>s"
set_binding 2 "Clipboard History" "$TARGET_DIR/toggle-clipboard.sh" "<Super>z"

# Update the overall list
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "['$PATH_PREFIX/custom0/', '$PATH_PREFIX/custom1/', '$PATH_PREFIX/custom2/']"

# 5. Trackpad Gestures & Autostart
echo -e "\n${GREEN}[5/5] Finalizing Trackpad & Autostart...${NC}"
mkdir -p "$HOME/.config/touchegg"
cp "$HOME/v2t-native-bundle/configs/touchegg.conf" "$HOME/.config/touchegg/"
sudo systemctl enable --now touchegg

# Setup CopyQ Autostart
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/copyq.desktop" <<EOF
[Desktop Entry]
Type=Application
Exec=copyq
Name=CopyQ
X-GNOME-Autostart-enabled=true
EOF

echo -e "\n${GREEN}================================================================${NC}"
echo -e "${GREEN}✅ INSTALLATION COMPLETE!${NC}"
echo -e "1. Voice-to-Text: Ctrl+F1"
echo -e "2. AI Voice Search: Ctrl+Alt+S"
echo -e "3. Clipboard History: Win+Z"
echo -e "4. Trackpad Gestures: 3 & 4 finger swipes"
echo -e "\n${RED}⚠️  ACTION REQUIRED: Please log out and log back in to activate everything.${NC}"
echo -e "${GREEN}================================================================${NC}"
