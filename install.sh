#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config/waybar-reminders"
SYSTEMD_DIR="$HOME/.config/systemd/user"

echo "================================"
echo "   way-noti Installation"
echo "================================"
echo ""

# Check dependencies
echo "Checking dependencies..."
MISSING_DEPS=""

if ! command -v python3 &> /dev/null; then
    MISSING_DEPS="$MISSING_DEPS python3"
fi

if ! command -v notify-send &> /dev/null; then
    MISSING_DEPS="$MISSING_DEPS notify-send"
fi

if ! command -v jq &> /dev/null; then
    MISSING_DEPS="$MISSING_DEPS jq"
fi

if ! command -v waybar &> /dev/null; then
    echo "⚠️  Warning: waybar not found. Make sure it's installed for full functionality."
fi

if [ ! -z "$MISSING_DEPS" ]; then
    echo "❌ Missing required dependencies:$MISSING_DEPS"
    echo ""
    echo "Please install them first:"
    echo "  Arch/Omarchy: sudo pacman -S$MISSING_DEPS"
    echo "  Ubuntu/Debian: sudo apt install$MISSING_DEPS"
    echo "  Fedora: sudo dnf install$MISSING_DEPS"
    exit 1
fi

echo "✓ All dependencies satisfied"
echo ""

# Create directories
echo "Creating directories..."
mkdir -p "$CONFIG_DIR"
mkdir -p "$SYSTEMD_DIR"
echo "✓ Directories created"
echo ""

# Copy files
echo "Installing files..."

# Copy daemon and module
cp "$SCRIPT_DIR/src/reminder-daemon.py" "$CONFIG_DIR/"
cp "$SCRIPT_DIR/src/waybar-reminder-module.sh" "$CONFIG_DIR/"
chmod +x "$CONFIG_DIR/reminder-daemon.py"
chmod +x "$CONFIG_DIR/waybar-reminder-module.sh"
echo "✓ Core scripts installed"

# Copy example config if no config exists
if [ ! -f "$CONFIG_DIR/reminders.json" ]; then
    cp "$SCRIPT_DIR/config/reminders.example.json" "$CONFIG_DIR/reminders.json"
    echo "✓ Example configuration installed"
else
    echo "✓ Existing configuration preserved"
fi

# Copy systemd service
cp "$SCRIPT_DIR/systemd/waybar-reminders.service" "$SYSTEMD_DIR/"
echo "✓ Systemd service installed"

# Copy documentation
cp "$SCRIPT_DIR/docs/waybar-config-snippet.jsonc" "$CONFIG_DIR/"
cp "$SCRIPT_DIR/docs/waybar-style-snippet.css" "$CONFIG_DIR/"
echo "✓ Documentation files copied"
echo ""

# Enable and start service
echo "Setting up systemd service..."
systemctl --user daemon-reload
systemctl --user enable waybar-reminders.service

# Check if service is already running
if systemctl --user is-active --quiet waybar-reminders.service; then
    echo "Restarting way-noti service..."
    systemctl --user restart waybar-reminders.service
else
    echo "Starting way-noti service..."
    systemctl --user start waybar-reminders.service
fi

# Check service status
if systemctl --user is-active --quiet waybar-reminders.service; then
    echo "✓ Service started successfully"
else
    echo "⚠️  Service failed to start. Check logs with:"
    echo "    journalctl --user -u waybar-reminders -n 50"
fi
echo ""

echo "================================"
echo "   Installation Complete!"
echo "================================"
echo ""
echo "Next steps:"
echo ""
echo "1. Add the custom module to your Waybar config:"
echo "   Edit: ~/.config/waybar/config.jsonc"
echo "   Reference: $CONFIG_DIR/waybar-config-snippet.jsonc"
echo ""
echo "2. Add styling to your Waybar:"
echo "   Edit: ~/.config/waybar/style.css"
echo "   Reference: $CONFIG_DIR/waybar-style-snippet.css"
echo ""
echo "3. Restart Waybar:"
echo "   Hyprland: pkill waybar && hyprctl dispatch exec waybar"
echo "   Sway: killall waybar && swaymsg exec waybar"
echo ""
echo "4. Configure your reminders:"
echo "   Edit: $CONFIG_DIR/reminders.json"
echo ""
echo "Service commands:"
echo "  Status:  systemctl --user status waybar-reminders"
echo "  Logs:    journalctl --user -u waybar-reminders -f"
echo "  Restart: systemctl --user restart waybar-reminders"
echo ""
echo "Enjoy way-noti! 🔔"