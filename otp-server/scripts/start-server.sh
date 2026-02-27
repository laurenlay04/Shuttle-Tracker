#!/usr/bin/env bash

# Ensure we are running from the "scripts" directory so the volume mount $(pwd)/.. is correct.
if [[ "$(basename "$PWD")" != "scripts" ]]; then
    echo "Error: Please run this script from the 'scripts' directory."
    exit 1
fi

# Stops and removes any existing Docker container bound to port 8080.
EXISTING=$(docker ps -q --filter "publish=8080")
if [ -n "$EXISTING" ]
then
    echo "Stopping existing container(s) on port 8080: $EXISTING"
    docker rm -f $EXISTING >/dev/null
fi

# For x86 devices (default).
if [ -z "${1-}" ]
then
    docker run --rm \
        -p 8080:8080 \
        -v "$(pwd)/..":/var/opentripplanner \
        -e JAVA_TOOL_OPTIONS="-Xmx4G" \
        --entrypoint java \
        opentripplanner/opentripplanner:latest \
        -cp "/app/resources:/app/classes:/app/libs/*" \
        org.opentripplanner.standalone.OTPMain \
        --load /var/opentripplanner/graph \
        --serve
# For Apple Silicon / ARM devices.
elif [ "$1" = "arm64" ]
then
    docker run --rm --platform linux/amd64 \
        -p 8080:8080 \
        -v "$(pwd)/..":/var/opentripplanner \
        -e JAVA_TOOL_OPTIONS="-Xmx4G" \
        --entrypoint java \
        opentripplanner/opentripplanner:latest \
        -cp "/app/resources:/app/classes:/app/libs/*" \
        org.opentripplanner.standalone.OTPMain \
        --load /var/opentripplanner/graph \
        --serve
fi