#!/usr/bin/env bash
# Open .ics files in Google Calendar (ics-to-gcal.desktop). Bump to re-run: v1
set -euo pipefail
update-desktop-database ~/.local/share/applications 2>/dev/null || true
xdg-mime default ics-to-gcal.desktop text/calendar text/x-vcalendar application/ics
