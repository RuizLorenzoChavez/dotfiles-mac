#!/usr/bin/env bash
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH"

if [[ -n "$PERCENTAGE" ]]; then
  osascript -e "set volume output volume $PERCENTAGE" >/dev/null 2>&1
fi
