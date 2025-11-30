#!/bin/bash
echo "🔍 Lunar Notification Diagnostic"
echo "================================"
echo ""

echo "1. Checking for notification daemons..."
ps aux | grep -E "dunst|mako|notifd|notification" | grep -v grep

echo ""
echo "2. Checking if notifd is installed..."
which notifd && echo "✅ notifd found" || echo "❌ notifd NOT found"

echo ""
echo "3. Checking DBus notification service..."
dbus-send --session --dest=org.freedesktop.DBus --type=method_call --print-reply /org/freedesktop/DBus org.freedesktop.DBus.ListNames | grep -i notif

echo ""
echo "4. Checking systemd services..."
systemctl --user list-units | grep -i notif

echo ""
echo "5. Testing DBus directly..."
gdbus call --session --dest org.freedesktop.Notifications --object-path /org/freedesktop/Notifications --method org.freedesktop.Notifications.GetCapabilities