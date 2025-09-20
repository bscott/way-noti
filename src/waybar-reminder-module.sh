#!/bin/bash

# Waybar custom module script for displaying upcoming reminders
UPCOMING_FILE="$HOME/.config/waybar-reminders/upcoming.json"

if [ ! -f "$UPCOMING_FILE" ]; then
    echo '{"text": "No reminders", "tooltip": "No upcoming reminders"}'
    exit 0
fi

# Read the upcoming reminders
upcoming=$(cat "$UPCOMING_FILE" 2>/dev/null)

if [ -z "$upcoming" ] || [ "$upcoming" = '{"upcoming": []}' ]; then
    echo '{"text": "󰃮 No reminders", "tooltip": "No upcoming reminders", "class": "no-reminders"}'
    exit 0
fi

# Parse upcoming reminders
count=$(echo "$upcoming" | jq '.upcoming | length')

if [ "$count" -eq 0 ]; then
    echo '{"text": "󰃮 No reminders", "tooltip": "No upcoming reminders", "class": "no-reminders"}'
    exit 0
fi

# Get the first (next) reminder
next_time=$(echo "$upcoming" | jq -r '.upcoming[0].time')
next_message=$(echo "$upcoming" | jq -r '.upcoming[0].message')
next_relative=$(echo "$upcoming" | jq -r '.upcoming[0].relative')

# Build tooltip with all upcoming reminders
tooltip="Upcoming reminders:\n"
for i in $(seq 0 $((count - 1))); do
    time=$(echo "$upcoming" | jq -r ".upcoming[$i].time")
    message=$(echo "$upcoming" | jq -r ".upcoming[$i].message")
    relative=$(echo "$upcoming" | jq -r ".upcoming[$i].relative")
    tooltip="${tooltip}• ${time} - ${message} (${relative})\n"
done

# Output JSON for Waybar
echo "{\"text\": \"󰃮 ${next_relative}: ${next_message}\", \"tooltip\": \"${tooltip}\", \"class\": \"has-reminders\"}"