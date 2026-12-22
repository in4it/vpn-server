#!/usr/bin/env bash
#
# Submit a new image to the DigitalOcean Marketplace listing (Droplet 1-Click).
#
# After "make install-digitalocean" built the snapshot, this script replaces the
# manual update in the Vendor Portal:
#
#   1. Looks up the newest in4it-vpn-server-* snapshot, and checks that it was
#      built after ./latest was changed to this version.
#   2. Takes the release notes from the GitHub release as reason for the update.
#   3. Prints the change and asks for confirmation.
#   4. Submits it with the Vendor API. The other listing fields (description,
#      software included, OS version) aren't sent, so they keep their value.
#
# Usage:
#   digitalocean_marketplace_release.sh [snapshot-id|latest] [version]
#
#   [snapshot-id|latest]  Optional. Defaults to the newest snapshot.
#   [version]             Optional. Defaults to the contents of ./latest.
#
# Configuration (environment, or .env in the root of the repo, which is gitignored):
#   DIGITALOCEAN_API_TOKEN  Token with write access, of the team that owns the
#                           listing and the snapshot.
#   DIGITALOCEAN_APP_ID     Optional. App ID of the listing (it's in the Vendor
#                           Portal URL). Defaults to the VPN Server listing.
#   ASSUME_YES=1            Skip the confirmation prompt.
#   DRY_RUN=1               Show the change, but don't submit it.
#
# An app that is "pending" or "in review" can't be updated: the API returns a 400.
# API: https://github.com/digitalocean/marketplace-partners#update-your-app-image-via-api
#
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
API="https://api.digitalocean.com"
GITHUB_REPO="in4it/vpn-server"
SNAPSHOT_PREFIX="in4it-vpn-server-"

if [ -z "${DIGITALOCEAN_API_TOKEN:-}" ] && [ -f "${REPO_ROOT}/.env" ]; then
  # shellcheck disable=SC1091
  . "${REPO_ROOT}/.env"
fi
APP_ID="${DIGITALOCEAN_APP_ID:-028205d47f962c993a3be564}" # https://marketplace.digitalocean.com/apps/vpn-server

die() { echo "error: $*" >&2; exit 1; }

case "${1:-}" in
  -h|--help) sed -n '2,31p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0;;
esac

for cmd in curl jq git; do
  command -v "$cmd" >/dev/null 2>&1 || die "$cmd not found in PATH"
done

SNAPSHOT_ID="${1:-latest}"
VERSION="${2:-$(tr -d '[:space:]' < "${REPO_ROOT}/latest")}"
[ -n "$VERSION" ] || die "empty version"

TOKEN="${DIGITALOCEAN_API_TOKEN:-}"
[ -n "$TOKEN" ] || die "set DIGITALOCEAN_API_TOKEN (environment or .env)"

# api <method> <path> [json-body]: prints the response, fails on an HTTP error.
# The token is passed on stdin, to keep it out of the process list.
api() {
  local out code args=(-sS --max-time 60 -X "$1" -H @- -H "Content-Type: application/json" -w $'\n%{http_code}')
  [ -n "${3:-}" ] && args+=(--data-binary "$3")
  out="$(curl "${args[@]}" "${API}$2" <<<"Authorization: Bearer ${TOKEN}")" || die "$1 $2 failed"
  code="${out##*$'\n'}"
  out="${out%$'\n'*}"
  case "$code" in
    2*) printf '%s\n' "$out";;
    403) die "$1 $2: HTTP 403: ${out}
The token needs write access, and must be of the team that owns the listing (this token's team: ${TEAM:-unknown}).
The snapshot must be in that team too: run make install-digitalocean with the same token.";;
    *) die "$1 $2: HTTP ${code}: ${out}";;
  esac
}

# The snapshot and the listing must be in the same team
ACCOUNT="$(api GET /v2/account)"
TEAM="$(jq -r '.account.team.name // "unknown"' <<<"$ACCOUNT")"

# --- snapshot ----------------------------------------------------------------
if [ "$SNAPSHOT_ID" = "latest" ]; then
  echo "==> Looking up the newest ${SNAPSHOT_PREFIX}* snapshot ..." >&2
  SNAPSHOTS="$(api GET "/v2/snapshots?resource_type=droplet&per_page=200")"
  SNAPSHOT="$(jq -c --arg prefix "$SNAPSHOT_PREFIX" \
    '[.snapshots[] | select(.name | startswith($prefix))] | sort_by(.created_at) | last // empty' <<<"$SNAPSHOTS")"
  [ -n "$SNAPSHOT" ] || die "no ${SNAPSHOT_PREFIX}* snapshot found, run make install-digitalocean first"
else
  [[ "$SNAPSHOT_ID" =~ ^[0-9]+$ ]] || die "invalid snapshot id '${SNAPSHOT_ID}'"
  SNAPSHOT="$(api GET "/v2/snapshots/${SNAPSHOT_ID}")"
  SNAPSHOT="$(jq -c '.snapshot' <<<"$SNAPSHOT")"
fi
SNAPSHOT_ID="$(jq -r '.id' <<<"$SNAPSHOT")"
SNAPSHOT_NAME="$(jq -r '.name' <<<"$SNAPSHOT")"
SNAPSHOT_CREATED="$(jq -r '.created_at' <<<"$SNAPSHOT")"

# The snapshot name has no version: a snapshot from before ./latest was changed
# to this version contains an older version.
if [ "$VERSION" = "$(tr -d '[:space:]' < "${REPO_ROOT}/latest")" ]; then
  BUMPED="$(git -C "$REPO_ROOT" log -1 --format=%ct -- latest)"
  CREATED="$(jq -r '.created_at | sub("\\.[0-9]+"; "") | fromdateiso8601' <<<"$SNAPSHOT")"
  [ "$CREATED" -gt "${BUMPED:-0}" ] ||
    die "snapshot ${SNAPSHOT_NAME} (${SNAPSHOT_CREATED}) is older than ${VERSION}, run make install-digitalocean first"
fi

# --- release notes -----------------------------------------------------------
echo "==> Getting release notes from the GitHub release ${VERSION} ..." >&2
NOTES="$(curl -fsSL --max-time 15 -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/${GITHUB_REPO}/releases/tags/${VERSION}" 2>/dev/null \
  | jq -r '.body // empty' | tr -d '\r' \
  | awk '/^#+ *What.s Changed/ {exit} NF {print}' \
  | sed -E 's/\[([^]]+)\]\(([^)]+)\)/\1 (\2)/g; s/`//g; s/^\* /- /' || true)"
if [ -z "$NOTES" ]; then
  echo "warning: no GitHub release notes found for ${VERSION}" >&2
  NOTES="Version ${VERSION}"
fi

# --- submit ------------------------------------------------------------------
PAYLOAD="$(jq -n --arg version "${VERSION#v}" --argjson image "$SNAPSHOT_ID" --arg reason "$NOTES" \
  '{version: $version, imageId: $image, reasonForUpdate: $reason}')"

cat >&2 <<EOT

About to update the DigitalOcean Marketplace listing:
  App:       ${APP_ID}
  Team:      ${TEAM} (must own the listing and the snapshot)
  Version:   ${VERSION#v}
  Snapshot:  ${SNAPSHOT_NAME} (${SNAPSHOT_ID}, created ${SNAPSHOT_CREATED})

Payload:
${PAYLOAD}
EOT

if [ "${DRY_RUN:-}" = "1" ]; then
  echo "==> Dry run: not submitted." >&2
  exit 0
fi

if [ "${ASSUME_YES:-}" != "1" ]; then
  printf '\nSubmit the new version? [y/N] ' >&2
  read -r reply
  case "$reply" in
    y|Y|yes|YES) ;;
    *) echo "Aborted." >&2; exit 1;;
  esac
fi

echo "==> Submitting ..." >&2
RESPONSE="$(api PATCH "/api/v1/vendor-portal/apps/${APP_ID}" "$PAYLOAD")"
echo "==> Submitted:" >&2
jq '{appId, name, status: .status.value, version: .customData.version, imageId: .customData.imageId}' <<<"$RESPONSE"
