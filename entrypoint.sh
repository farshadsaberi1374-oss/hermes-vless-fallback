#!/bin/sh
set -eu

fail() {
    printf "%s\n" "$1" >&2
    exit 1
}

export TLS_CERT_FILE="${TLS_CERT_FILE:-/etc/ssl/certs/ssl-cert-snakeoil.pem}"
export TLS_KEY_FILE="${TLS_KEY_FILE:-/etc/ssl/private/ssl-cert-snakeoil.key}"
export VLESS_UUID="${VLESS_UUID:-}"

if ! jq -en 'env.VLESS_UUID | test("^[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}$") and . != "00000000-0000-0000-0000-000000000000"' >/dev/null; then
    fail "Set VLESS_UUID to a non-zero UUID."
fi
[ -f "$TLS_CERT_FILE" ] && [ -s "$TLS_CERT_FILE" ] && [ -r "$TLS_CERT_FILE" ] || fail "TLS_CERT_FILE must point to a readable certificate."
[ -f "$TLS_KEY_FILE" ] && [ -s "$TLS_KEY_FILE" ] && [ -r "$TLS_KEY_FILE" ] || fail "TLS_KEY_FILE must point to a readable private key."

umask 077
runtime_config="$(mktemp /tmp/xray-config.XXXXXX)"
jq '
.inbounds[0].settings.clients[0].id = env.VLESS_UUID
| .inbounds[0].streamSettings.tlsSettings.certificates[0].certificateFile = env.TLS_CERT_FILE
| .inbounds[0].streamSettings.tlsSettings.certificates[0].keyFile = env.TLS_KEY_FILE
' /etc/xray/config.json > "$runtime_config"
unset VLESS_UUID
exec /usr/local/bin/xray run -config "$runtime_config"
