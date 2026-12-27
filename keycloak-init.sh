#!/usr/bin/env bash
# Sets the demo user's password in the POC's Keycloak realm over the Admin REST
# API, and does nothing when the user already has a password. Run by OpenTofu
# (ardotconsulting/pocs) after the Keycloak service is up; the realm import
# brings the user without credentials, because a realm file needs a pre-hashed
# password and this API hashes a plain one.
#
# Needs: curl, jq. Environment (set by OpenTofu, never stored in the repo):
#   ISSUER_URL      https://auth.<slug>.poc.ardotconsulting.com
#   REALM           realm name
#   ADMIN_USER      bootstrap admin username (master realm)
#   ADMIN_PASSWORD  bootstrap admin password
#   DEMO_USER       username to set the password for
#   DEMO_PASSWORD   new plain-text password
set -euo pipefail

log() { echo "keycloak-init: $*"; }

# 1. An admin token from the master realm (the bootstrap admin is temporary
#    and lives only in master).
token=""
for i in $(seq 1 60); do
  if token=$(curl -sf -m 10 -X POST "$ISSUER_URL/realms/master/protocol/openid-connect/token" \
      -H 'Content-Type: application/x-www-form-urlencoded' \
      --data-urlencode 'grant_type=password' \
      --data-urlencode "client_id=admin-cli" \
      --data-urlencode "username=$ADMIN_USER" \
      --data-urlencode "password=$ADMIN_PASSWORD" | jq -r '.access_token // empty'); then
    [ -n "$token" ] && break
  fi
  log "waiting for Keycloak ($i/60)"; sleep 5
done
[ -n "$token" ] || { log "Keycloak never answered"; exit 1; }
log "signed in to master realm"

# 2. The demo user's id in the realm.
user_id=$(curl -sf -m 10 "$ISSUER_URL/admin/realms/$REALM/users?username=$DEMO_USER&exact=true" \
    -H "Authorization: Bearer $token" | jq -r '.[0].id // empty')
[ -n "$user_id" ] || { log "user $DEMO_USER not in realm $REALM (realm import missing?)"; exit 1; }

# 3. Idempotent: stop if a password credential already exists.
has_pw=$(curl -sf -m 10 "$ISSUER_URL/admin/realms/$REALM/users/$user_id/credentials" \
    -H "Authorization: Bearer $token" | jq -r '[.[] | select(.type == "password")] | length')
if [ "${has_pw:-0}" -gt 0 ]; then
  log "$DEMO_USER already has a password; leaving it"
  exit 0
fi

# 4. Set it (Keycloak hashes the plain value).
code=$(curl -s -o /dev/null -w '%{http_code}' -m 10 -X PUT \
    "$ISSUER_URL/admin/realms/$REALM/users/$user_id/reset-password" \
    -H "Authorization: Bearer $token" -H 'Content-Type: application/json' \
    -d "$(jq -n --arg p "$DEMO_PASSWORD" '{type:"password", value:$p, temporary:false}')")
[ "$code" = "204" ] || { log "reset-password answered HTTP $code"; exit 1; }
log "password set for $DEMO_USER"
