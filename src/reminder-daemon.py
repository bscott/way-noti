#!/usr/bin/env python3

import json
import os
import sys
import time
import subprocess
from datetime import datetime, timedelta
from pathlib import Path
import signal

CONFIG_FILE = Path.home() / ".config" / "waybar-reminders" / "reminders.json"
STATE_FILE = Path.home() / ".config" / "waybar-reminders" / ".state.json"
UPCOMING_FILE = Path.home() / ".config" / "waybar-reminders" / "upcoming.json"

def load_reminders():
    """Load reminders from config file"""
    if not CONFIG_FILE.exists():
        return []

    with open(CONFIG_FILE, 'r') as f:
        data = json.load(f)
        return data.get('reminders', [])

def load_state():
    """Load state to track which reminders have been shown today"""
    if not STATE_FILE.exists():
        return {}

    try:
        with open(STATE_FILE, 'r') as f:
            return json.load(f)
    except:
        return {}

def save_state(state):
    """Save state to file"""
    STATE_FILE.parent.mkdir(parents=True, exist_ok=True)
    with open(STATE_FILE, 'w') as f:
        json.dump(state, f, indent=2)

def send_notification(title, message, urgency="normal"):
    """Send notification using notify-send"""
    try:
        subprocess.run([
            "notify-send",
            "-u", urgency,
            "-i", "appointment-reminder",
            title,
            message
        ], check=True)
    except subprocess.CalledProcessError:
        print(f"Failed to send notification: {title} - {message}")

def should_show_reminder(reminder, now, state):
    """Check if a reminder should be shown now"""
    reminder_time_str = reminder.get('time', '')
    if not reminder_time_str:
        return False

    try:
        reminder_time = datetime.strptime(reminder_time_str, "%H:%M").time()
        reminder_datetime = datetime.combine(now.date(), reminder_time)

        # Check if it's within the current minute
        if not (now.replace(second=0, microsecond=0) <= reminder_datetime < now.replace(second=0, microsecond=0) + timedelta(minutes=1)):
            return False

        # Check repeat settings
        repeat = reminder.get('repeat', 'none')

        if repeat == 'none':
            # Check if specific date matches
            if 'date' in reminder:
                reminder_date = datetime.strptime(reminder['date'], "%Y-%m-%d").date()
                if now.date() != reminder_date:
                    return False
        elif repeat == 'daily':
            pass  # Always show
        elif repeat == 'weekdays':
            if now.weekday() >= 5:  # Saturday = 5, Sunday = 6
                return False
        elif repeat == 'weekends':
            if now.weekday() < 5:
                return False

        # Check if already shown today
        state_key = f"{now.date()}_{reminder_time_str}_{reminder.get('message', '')}"
        if state_key in state:
            return False

        return True
    except:
        return False

def update_upcoming_reminders(reminders):
    """Update file with upcoming reminders for Waybar to display"""
    now = datetime.now()
    upcoming = []

    for reminder in reminders:
        try:
            reminder_time = datetime.strptime(reminder.get('time', ''), "%H:%M").time()
            reminder_datetime = datetime.combine(now.date(), reminder_time)

            # If time has passed today, consider tomorrow
            if reminder_datetime < now:
                reminder_datetime += timedelta(days=1)

            # Only include reminders in next 4 hours
            if reminder_datetime - now <= timedelta(hours=4):
                repeat = reminder.get('repeat', 'none')

                # Check if reminder applies based on repeat settings
                check_date = reminder_datetime.date()
                if repeat == 'weekdays' and check_date.weekday() >= 5:
                    continue
                elif repeat == 'weekends' and check_date.weekday() < 5:
                    continue
                elif repeat == 'none' and 'date' in reminder:
                    reminder_date = datetime.strptime(reminder['date'], "%Y-%m-%d").date()
                    if check_date != reminder_date:
                        continue

                time_diff = reminder_datetime - now
                hours = int(time_diff.total_seconds() // 3600)
                minutes = int((time_diff.total_seconds() % 3600) // 60)

                if hours > 0:
                    time_str = f"in {hours}h {minutes}m"
                else:
                    time_str = f"in {minutes}m"

                upcoming.append({
                    "time": reminder_time.strftime("%H:%M"),
                    "message": reminder.get('message', ''),
                    "relative": time_str
                })
        except:
            continue

    # Sort by time
    upcoming.sort(key=lambda x: x['time'])

    # Save to file for Waybar
    UPCOMING_FILE.parent.mkdir(parents=True, exist_ok=True)
    with open(UPCOMING_FILE, 'w') as f:
        json.dump({"upcoming": upcoming[:3]}, f, indent=2)  # Show max 3 upcoming

def main():
    """Main daemon loop"""
    print("Starting Waybar reminder daemon...")

    # Handle graceful shutdown
    def signal_handler(sig, frame):
        print("\nShutting down reminder daemon...")
        sys.exit(0)

    signal.signal(signal.SIGINT, signal_handler)
    signal.signal(signal.SIGTERM, signal_handler)

    while True:
        now = datetime.now()
        reminders = load_reminders()
        state = load_state()

        # Check each reminder
        for reminder in reminders:
            if should_show_reminder(reminder, now, state):
                send_notification(
                    "Reminder",
                    reminder.get('message', 'Reminder'),
                    "normal"
                )

                # Mark as shown
                state_key = f"{now.date()}_{reminder.get('time', '')}_{reminder.get('message', '')}"
                state[state_key] = True
                save_state(state)

        # Update upcoming reminders file
        update_upcoming_reminders(reminders)

        # Clean old state entries (older than 2 days)
        cutoff = (now - timedelta(days=2)).date()
        state = {k: v for k, v in state.items()
                if not k.startswith(str(cutoff)) and not k.startswith(str(cutoff - timedelta(days=1)))}
        save_state(state)

        # Sleep until next minute
        sleep_time = 60 - now.second
        time.sleep(sleep_time)

if __name__ == "__main__":
    main()