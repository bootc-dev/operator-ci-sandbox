#!/bin/bash
# Mirrors the build-node-images job of bink's integration-tests workflow
# (ostree disk image only for now).

. ./lib.sh
set -x

on_exit() {
    local rc=$?
    podman rm -f bink-registry >/dev/null 2>&1 || true
    [ "$rc" -eq 0 ] || collect_logs
    exit "$rc"
}
trap on_exit EXIT

cd "$BINK_SRC/node-images/fedora"

podman run -d -p 5000:5000 --name bink-registry docker.io/library/registry:2

make build-bootc-image "${NODE_MAKE_ARGS[@]}"

TAG=$(node_make print-image-tag)
BOOTC_SRC=$(node_make print-bootc-image)

# Round-trip through a registry so the digest matches what bcvk sees
podman tag "$BOOTC_SRC" "localhost:5000/node:$TAG"
podman push --tls-verify=false "localhost:5000/node:$TAG"
podman rmi "$BOOTC_SRC" || true
podman pull --tls-verify=false "localhost:5000/node:$TAG"
podman tag "localhost:5000/node:$TAG" "$BOOTC_SRC"
echo "Bootc image digest: $(podman inspect --format '{{.Digest}}' "$BOOTC_SRC")"

make build-disk-image "${NODE_MAKE_ARGS[@]}"

NODE_IMAGE=$(node_make print-node-image)
podman image inspect --format '{{.Architecture}} {{.Size}} {{.Labels}}' "$NODE_IMAGE"
podman images
df -h /
