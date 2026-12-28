#!/usr/bin/env bash
# Run by cron every minute
source "$(dirname "$0")/lib.sh"
shopt -s nullglob
for rec in "$DATA"/records/*.json; do
  lab=$(basename "$rec" .json)
  if ! status=$(jq -er .status "$rec" 2>/dev/null); then log "$lab: SKIP unreadable record"; continue; fi
  [[ $status == destroyed ]] && continue
  expires=$(jq -r '.expires_at // ""' "$rec")
  if ! valid_utc "$expires"; then log "$lab: SKIP missing or invalid expiry"; continue; fi
  if (( $(date -u +%s) >= $(date -u -d "$expires" +%s) )); then
    log "$lab: expired at $expires"
    "$ROOT/scripts/destroy-lab.sh" "$lab" --scheduled || log "$lab: not removed, see message above"
  else
    log "$lab: active until $expires"
  fi
done
