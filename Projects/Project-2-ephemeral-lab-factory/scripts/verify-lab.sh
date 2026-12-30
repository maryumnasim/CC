#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
[[ $# -eq 1 ]] && valid_lab "$1" || die "usage: $0 LAB_ID"
lab=$1
[[ -f $DATA/records/$lab.json ]] || die "no record for $lab"
owner=$(field "$lab" owner) env=$(field "$lab" environment) profile=$(field "$lab" profile)
count=$(field "$lab" count) expires=$(field "$lab" expires_at)
case $profile in
  web) port=80; check="systemctl is-active nginx" ;;
  php) port=8080; check="systemctl is-active nginx php8.3-fpm" ;;
  devops) port=8081; check="systemctl is-active docker && sudo docker compose -f /opt/lab/compose.yml ps --status running -q | grep -q ." ;;
  *) die "unknown profile" ;;
esac

json=$(aws ec2 describe-instances --filters Name=tag:Project,Values=ephemeral-lab-factory \
  Name=tag:Owner,Values="$owner" Name=tag:Environment,Values="$env" Name=instance-state-name,Values=running \
  --query 'Reservations[].Instances[]' --output json)
found=$(jq length <<<"$json")
(( found == count )) || die "expected $count instances, found $found"
bad=$(jq --arg p "$profile" --arg x "$expires" \
  '[.[] | (.Tags|from_entries) | select(.Profile!=$p or .ExpiresAt!=$x)] | length' <<<"$json")
(( bad == 0 )) || die "tags do not match the record"
log "PASS tags: $found instance(s)"

while read -r id ip; do
  ssh -n -i ~/.ssh/lab_factory -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o LogLevel=ERROR ubuntu@"$ip" "$check" >/dev/null || die "$id service check failed"
  url="http://$ip:$port/"; [[ $port == 80 ]] && url="http://$ip/"
  page=$(curl -fsS --max-time 10 "$url") || die "$url not reachable"
  for text in "Owner: $owner" "Environment: $env" "Profile: $profile" "ExpiresAt: $expires" "$id"; do
    grep -qF "$text" <<<"$page" || die "$url is missing '$text'"
  done
  log "PASS $id service and page $url"
done < <(jq -r '.[] | "\(.InstanceId) \(.PublicIpAddress)"' <<<"$json")
log "$lab verified"
