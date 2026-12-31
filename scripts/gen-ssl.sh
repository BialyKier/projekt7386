#!bin/bash

# GENERATE SSL CERTIFICATE FOR NGINX

handle_error() {
    echo "Error occurred in script at line: $1"
    exit 1
}
trap 'handle_error $LINENO' ERR
set -e


