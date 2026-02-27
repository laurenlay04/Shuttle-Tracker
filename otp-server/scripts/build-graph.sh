#!/usr/bin/env bash

# Move to repository data directory.
cd ../data

# For x86 devices (default).
if [ -z "${1-}" ]
then
    docker run --rm \
        -v "$(pwd)":/var/opentripplanner \
        -e JAVA_TOOL_OPTIONS="-Xmx4G" \
        opentripplanner/opentripplanner:latest \
        --build --save
# For Apple Silicon / ARM devices.
elif [ "$1" = "arm64" ]
then
    docker run --rm --platform linux/amd64 \
        -v "$(pwd)":/var/opentripplanner \
        -e JAVA_TOOL_OPTIONS="-Xmx4G" \
        opentripplanner/opentripplanner:latest \
        --build --save
fi

# Move graph.obj to the repository's graph directory.
mv graph.obj ../graph