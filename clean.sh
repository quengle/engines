#!/bin/bash
# removes everything build.sh created outside vendor/: the emglken checkout (with its cargo
# registry and build output) and the docker image(s). vendor/emglken stays, so the app keeps working.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
if [ -d "$here/../../Quengle.xcodeproj" ]; then root="$(cd "$here/../.." && pwd)"; else root="$here"; fi

rm -rf "$root/build/emglken"
docker images -q 'emglken-quengle' | sort -u | xargs -r docker rmi -f
# the base image the Dockerfile builds on (emscripten/emsdk); only remove if nothing else uses it
echo "also unused now, if you want the space back:"
echo "  docker rmi emscripten/emsdk:5.0.5   # base image"
echo "  docker builder prune                # build cache"
echo "  (OrbStack itself: quit it, or uninstall via OrbStack > Settings if docker isn't used for anything else)"
