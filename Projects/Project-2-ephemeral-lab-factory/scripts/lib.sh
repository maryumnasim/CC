# Shared settings, sourced by the other scripts
set -euo pipefail
export PATH="$HOME/lab-venv/bin:/usr/local/bin:/usr/bin:/bin"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TF_DIR="$ROOT/terraform/environments"
DATA="$HOME/lab-factory"          # runtime records, outside the repository
mkdir -p "$DATA/records" "$DATA/locks"
export AWS_REGION=ap-southeast-1 AWS_DEFAULT_REGION=ap-southeast-1

log() { echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) $*"; }
die() { log "ERROR: $*" >&2; exit 1; }
valid_utc() { [[ $1 =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]] && date -u -d "$1" +%s >/dev/null 2>&1; }
valid_lab() { [[ $1 =~ ^[a-z0-9-]{3,20}-(dev|test|demo)$ ]]; }
# Run Terraform against one lab's workspace only
tf() { local ws=$1; shift; TF_WORKSPACE="$ws" terraform -chdir="$TF_DIR" "$@"; }
has_workspace() { terraform -chdir="$TF_DIR" workspace list | tr -d '* ' | grep -qx "$1"; }
lock_lab() { exec 9>"$DATA/locks/$1.lock"; flock -n 9 || die "$1: another operation is running"; }
field() { jq -er ".$2" "$DATA/records/$1.json"; }
