#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Beep - Remove white screen & restart bad apps
# @raycast.mode compact

# Optional parameters:

osascript -e 'beep';

# Restart Toggl
pkill -x "Toggl Track" 2>/dev/null || true
