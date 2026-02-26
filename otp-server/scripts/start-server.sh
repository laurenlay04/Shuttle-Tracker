#!/usr/bin/env bash

# Change directory to location of graph.obj
cd ../graph

# For x86 devices (default).
if [ -z "${1-}" ]
then
    exec docker run --rm \
        -p 8080:8080 \
        -v "$(pwd)":/var/opentripplanner \
        -e JAVA_OPTIONS="-Xmx4G" \
        opentripplanner/opentripplanner:latest \
        --load --serve
fi

# Return directory to scripts.
cd ../scripts