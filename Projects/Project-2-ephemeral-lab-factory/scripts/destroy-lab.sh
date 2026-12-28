#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
[[ $# -ge 1 ]] && valid_lab "$1" || die "usage: $0 LAB_ID [--scheduled]"
lab=$1 mode=${2:-manual}
rec="$DATA/records/$lab.json"
[[ -f $rec ]] || die "$lab: no record"
lock_lab "$lab"

owner=$(field "$lab" owner) env=$(field "$lab" environment) expires=$(field "$lab" expires_at)
ws=$(field "$lab" workspace)
[[ $ws == "$lab" && $lab == "$owner-$env" ]] || die "$lab: ambiguous state mapping, skipped"
valid_utc "$expires" || die "$lab: invalid expiry, skipped"
has_workspace "$ws" || die "$lab: workspace missing, skipped"

state=$(tf "$ws" show -json)
tagged=$(jq '[.. | objects | .values? | objects | .tags? | objects | select(has("Owner"))]' <<<"$state")
(( $(jq length <<<"$tagged") > 0 )) || die "$lab: state is empty, skipped"
jq -e --arg o "$owner" --arg e "$env" --arg x "$expires" \
  'all(.[]; .Owner==$o and .Environment==$e and .ExpiresAt==$x)' <<<"$tagged" >/dev/null \
  || die "$lab: inconsistent tags, skipped"

if [[ $mode == --scheduled ]]; then
  (( $(date -u +%s) >= $(date -u -d "$expires" +%s) )) || die "$lab: not expired, skipped"
else
  read -rp "Type $lab to destroy it: " answer
  [[ $answer == "$lab" ]] || die "cancelled"
fi

log "$lab: CLEANUP STARTED (mode=$mode, workspace=$ws, expires=$expires)"
if tf "$ws" destroy -auto-approve -input=false -no-color -var-file="$DATA/records/$lab.tfvars"; then
  jq '.status="destroyed"' "$rec" > "$rec.tmp" && mv "$rec.tmp" "$rec"
  log "$lab: CLEANUP SUCCEEDED"
else
  log "$lab: CLEANUP FAILED, will retry"
  exit 1
fi
