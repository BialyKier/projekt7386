#!/usr/bin/env bash

# GENERATE SSL CERTIFICATE FOR NGINX

# 1 Error handling

set -Eeuo pipefail

handle_error() {
    local exit_code=$?
    echo "Error occurred in script at line: $1 (command: $2, exit code: $exit_code)" >&2
    exit "$exit_code"
}
trap 'handle_error "$LINENO" "$BASH_COMMAND"' ERR

# if [[ -f .env ]]; then
#     set -a
#     source .env
#     set +a
# else
#     echo "Error: .env file not found." >&2
#     exit 1
# fi

# 2 Variables

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CERT_DIR_NAME_HOST="$PROJECT_ROOT/ssl"
CERT_DIR_NAME="/certs"

HOST_UID=$(id -u)
HOST_GID=$(id -g)

FILE_NAME="dyplomowa"
ALPINE_IMG_VERSION="alpine:3.23"

KEY_FILE="${CERT_DIR_NAME_HOST}/$FILE_NAME.key"
CRT_FILE="${CERT_DIR_NAME_HOST}/$FILE_NAME.crt"

if [[ -s "$KEY_FILE" && -s "$CRT_FILE" && "${1:-}" != "--force" ]]; then
    echo "SSL certificates already exist in $CERT_DIR_NAME_HOST (use --force to regenerate)."
    exit 0
fi

if ! command -v docker >/dev/null 2>&1; then
    echo "Docker could not be found." >&2
    exit 2
fi

echo "Verifying destination directory for SSL certificates..."

mkdir -p "$CERT_DIR_NAME_HOST"

echo "Certificate directory verified: $CERT_DIR_NAME_HOST"
echo "Generating SSL certificate..."

# 3 Generate SSL certificate

docker run --rm \
    -v "$CERT_DIR_NAME_HOST":"$CERT_DIR_NAME" \
    -e ENV_CERT_DIR_NAME="$CERT_DIR_NAME" \
    -e ENV_FILE_NAME="$FILE_NAME" \
    -e ENV_HOST_UID="$HOST_UID" \
    -e ENV_HOST_GID="$HOST_GID" \
    "$ALPINE_IMG_VERSION" sh -c '
    apk add --no-cache openssl && \
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout "$ENV_CERT_DIR_NAME/$ENV_FILE_NAME.key" \
        -out "$ENV_CERT_DIR_NAME/$ENV_FILE_NAME.crt" \
        -subj "/C=PL/ST=Mazowieckie/L=Warszawa/O=MojaFirma/OU=IT/CN=localhost" \
        -addext "subjectAltName=DNS:localhost,IP:127.0.0.1" && \
        chown "$ENV_HOST_UID:$ENV_HOST_GID" "$ENV_CERT_DIR_NAME/$ENV_FILE_NAME.key" "$ENV_CERT_DIR_NAME/$ENV_FILE_NAME.crt" && \
        chmod 600 "$ENV_CERT_DIR_NAME/$ENV_FILE_NAME.key" && \
        chmod 644 "$ENV_CERT_DIR_NAME/$ENV_FILE_NAME.crt"
        '
echo "Generated files:"
ls -l "$CERT_DIR_NAME_HOST"