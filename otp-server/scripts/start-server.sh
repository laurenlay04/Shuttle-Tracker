#!/usr/bin/env bash

# Change directory to location of graph.obj
cd ../graph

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
        -v "$(pwd)":/var/opentripplanner \
        -e JAVA_OPTIONS="-Xmx4G" \
        -e JAVA_TOOL_OPTIONS="-Xmx4G" \
        opentripplanner/opentripplanner:latest \
        --load --serve
# For Apple Silicon / ARM devices.
elif [ "$1" = "arm64" ]
then
    docker run --rm --platform linux/amd64 \
        -p 8080:8080 \
        -v "$(pwd)":/var/opentripplanner \
        -e JAVA_OPTIONS="-Xmx4G" \
        -e JAVA_TOOL_OPTIONS="-Xmx4G" \
        opentripplanner/opentripplanner:latest \
        --load --serve
fi

# Return directory to scripts.
cd ../scripts