#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"
[[ $# -eq 5 ]] || die "usage: $0 OWNER dev|test|demo web|php|devops COUNT EXPIRES_AT_UTC"
owner=$1 env=$2 profile=$3 count=$4 expires=$5
lab="$owner-$env"

valid_lab "$lab" || die "bad owner or environment"
[[ $profile =~ ^(web|php|devops)$ ]] || die "bad profile"
[[ $count =~ ^[1-3]$ ]] || die "count must be 1-3"
valid_utc "$expires" || die "ExpiresAt must look like 2027-01-10T12:00:00Z"
(( $(date -u -d "$expires" +%s) > $(date -u +%s) )) || die "ExpiresAt must be in the future"
lock_lab "$lab"

# At most three instances per environment, counted across all labs
others=$(aws ec2 describe-instances --filters \
  Name=tag:Project,Values=ephemeral-lab-factory Name=tag:Environment,Values="$env" \
  Name=instance-state-name,Values=pending,running,stopping,stopped \
  --query "length(Reservations[].Instances[?!(Tags[?Key=='Owner'&&Value=='$owner'])][])" --output text)
(( others + count <= 3 )) || die "environment $env would exceed 3 instances ($others already in use)"

terraform -chdir="$TF_DIR" init -input=false >/dev/null
has_workspace "$lab" || terraform -chdir="$TF_DIR" workspace new "$lab"

vars="$DATA/records/$lab.tfvars"
printf 'owner = "%s"\nenvironment = "%s"\nprofile = "%s"\ninstance_count = %s\nexpires_at = "%s"\n' \
  "$owner" "$env" "$profile" "$count" "$expires" > "$vars"

plan="$DATA/${lab:?}.tfplan"
tf "$lab" plan -input=false -var-file="$vars" -out="$plan"
# Record before apply, so a partly created lab still expires
jq -n --arg l "$lab" --arg o "$owner" --arg e "$env" --arg p "$profile" --argjson c "$count" \
  --arg x "$expires" --arg d "$TF_DIR" \
  '{lab_id:$l,owner:$o,environment:$e,profile:$p,count:$c,expires_at:$x,workspace:$l,state_dir:$d,status:"active"}' \
  > "$DATA/records/$lab.json"
tf "$lab" apply -input=false "$plan"

cd "$ROOT/ansible"
export LAB_OWNER="$owner" LAB_ENV="$env"
n=0
for _ in {1..30}; do
  n=$(ansible-inventory -i inventory/aws_ec2.yml --list | jq '._meta.hostvars | length')
  (( n == count )) && break
  sleep 10
done
(( n == count )) || die "inventory shows $n of $count hosts"
ansible-playbook -i inventory/aws_ec2.yml site.yml
tf "$lab" output
log "$lab provisioned, expires $expires"
