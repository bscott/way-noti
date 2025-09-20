# way-noti

A lightweight reminder and notification system for Waybar in Hyprland/Sway window managers. Display upcoming reminders in your status bar and receive desktop notifications at scheduled times.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Python](https://img.shields.io/badge/python-3.6%2B-blue)
![Waybar](https://img.shields.io/badge/waybar-compatible-green)

## Features

- 📅 **Flexible Scheduling**: Daily, weekday, weekend, or one-time reminders
- 🔔 **Desktop Notifications**: Native notifications via `notify-send`
- 📊 **Waybar Integration**: Display upcoming reminders in your status bar
- 🎨 **Customizable Appearance**: Style reminders to match your theme
- 🚀 **Lightweight**: Simple Python daemon with minimal dependencies
- 📝 **JSON Configuration**: Easy to edit reminder configuration

## Example

![way-noti notification example](way-noti.png)

## Prerequisites

- Python 3.6+
- Waybar
- Hyprland or Sway window manager
- `notify-send` (usually part of `libnotify`)
- `jq` (for JSON parsing in shell script)
- systemd (for service management)

## Installation

### Quick Install

```bash
git clone https://github.com/yourusername/way-noti.git
cd way-noti
./install.sh
```

### Manual Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/way-noti.git
cd way-noti
```

2. Copy files to appropriate locations:
```bash
# Create config directory
mkdir -p ~/.config/waybar-reminders

# Copy core files
cp src/reminder-daemon.py ~/.config/waybar-reminders/
cp src/waybar-reminder-module.sh ~/.config/waybar-reminders/
cp config/reminders.example.json ~/.config/waybar-reminders/reminders.json

# Make scripts executable
chmod +x ~/.config/waybar-reminders/*.{py,sh}

# Install systemd service
mkdir -p ~/.config/systemd/user/
cp systemd/waybar-reminders.service ~/.config/systemd/user/

# Enable and start service
systemctl --user daemon-reload
systemctl --user enable --now waybar-reminders.service
```

3. Configure Waybar (see Configuration section)

## Configuration

### 1. Reminder Configuration

Edit `~/.config/waybar-reminders/reminders.json`:

```json
{
  "reminders": [
    {
      "time": "09:00",
      "message": "Daily standup meeting",
      "repeat": "weekdays"
    },
    {
      "time": "12:30",
      "message": "Lunch break",
      "repeat": "daily"
    },
    {
      "time": "17:00",
      "message": "Review pull requests",
      "repeat": "weekdays"
    },
    {
      "date": "2025-01-25",
      "time": "14:00",
      "message": "Project deadline",
      "repeat": "none"
    }
  ]
}
```

#### Repeat Options

- `daily`: Shows every day
- `weekdays`: Monday through Friday only
- `weekends`: Saturday and Sunday only
- `none`: One-time reminder (requires `date` field in YYYY-MM-DD format)

### 2. Waybar Configuration

Add to your `~/.config/waybar/config.jsonc`:

```jsonc
// Add "custom/reminders" to your modules list
"modules-right": [
    "custom/reminders",
    // ... other modules
],

// Add this configuration block
"custom/reminders": {
    "exec": "$HOME/.config/waybar-reminders/waybar-reminder-module.sh",
    "interval": 60,
    "return-type": "json",
    "format": "{}",
    "on-click": "xdg-open $HOME/.config/waybar-reminders/reminders.json"
}
```

### 3. Waybar Styling

Add to your `~/.config/waybar/style.css`:

```css
#custom-reminders {
    padding: 0 10px;
    margin: 0 5px;
}

#custom-reminders.no-reminders {
    color: #888888;
}

#custom-reminders.has-reminders {
    color: #ff9800;
    font-weight: bold;
}
```

### 4. Restart Waybar

```bash
pkill waybar && hyprctl dispatch exec waybar
# Or for Sway:
# killall waybar && swaymsg exec waybar
```

## Usage

### Managing Reminders

- **Edit reminders**: Click on the reminder module in Waybar or edit `~/.config/waybar-reminders/reminders.json`
- **Apply changes**: The daemon automatically reloads the configuration every minute

### Service Management

```bash
# Check service status
systemctl --user status waybar-reminders

# View logs
journalctl --user -u waybar-reminders -f

# Restart service (after config changes)
systemctl --user restart waybar-reminders

# Stop service
systemctl --user stop waybar-reminders

# Start service
systemctl --user start waybar-reminders
```

## How It Works

1. **Daemon Process**: A Python daemon runs in the background, checking every minute for scheduled reminders
2. **Notifications**: When a reminder time matches, it sends a desktop notification via `notify-send`
3. **Waybar Module**: A shell script reads upcoming reminders and formats them for display in Waybar
4. **State Tracking**: The daemon tracks shown reminders to prevent duplicates

## Troubleshooting

### Notifications not appearing

1. Check if `notify-send` is installed:
```bash
which notify-send
```

2. Test notification manually:
```bash
notify-send "Test" "This is a test notification"
```

3. Check service logs:
```bash
journalctl --user -u waybar-reminders -n 50
```

### Waybar module not showing

1. Verify the module script is executable:
```bash
ls -la ~/.config/waybar-reminders/waybar-reminder-module.sh
```

2. Test the script manually:
```bash
~/.config/waybar-reminders/waybar-reminder-module.sh
```

3. Check if `jq` is installed:
```bash
which jq
```

### Service not starting

1. Check for Python errors:
```bash
python3 ~/.config/waybar-reminders/reminder-daemon.py
```

2. Verify systemd service file:
```bash
systemctl --user cat waybar-reminders
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Inspired by the Waybar community and Hyprland ecosystem
- Built for [Omarchy](https://omarchy.org/) users and the broader Hyprland/Sway community

## Author

Created for the Waybar/Hyprland community

## Support

If you find this project useful, please consider:
- ⭐ Starring the repository
- 🐛 Reporting bugs
- 💡 Suggesting new features
- 📖 Improving documentation