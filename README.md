# Hermes VLESS fallback

The container runs Xray on port 443 with TLS and WebSocket transport.

## Deployment

- Generate a new UUID with `xray uuid` or a trusted UUID generator. Set it as the runtime secret `VLESS_UUID` and configure the same value on each authorized client. The previously committed UUID is public and must not be reused.
- Mount a PEM certificate chain and matching private key as read-only files. Set `TLS_CERT_FILE` and `TLS_KEY_FILE` to their paths inside the container. The defaults are `/etc/ssl/certs/ssl-cert-snakeoil.pem` and `/etc/ssl/private/ssl-cert-snakeoil.key`.
- Restart the service with the new settings and verify a connection using the new UUID. Verify that the previous UUID is rejected. Keep the UUID and private key out of Git and the build context.

Startup validates the UUID format and the presence of the TLS files. The effective config is written to a container-local file readable only by its owner.
