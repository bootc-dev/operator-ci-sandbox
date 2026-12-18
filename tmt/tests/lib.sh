#!/bin/bash
# Shared settings for the bink Testing Farm tests (run as root).

set -euo pipefail

BINK_REPO=${BINK_REPO:-https://github.com/bootc-dev/bink.git}
BINK_REF=${BINK_REF:-main}
BINK_SRC=${BINK_SRC:-/var/tmp/bink}
KUBE_MINOR=${KUBE_MINOR:-1.36}
FEDORA_VERSION=${FEDORA_VERSION:-45}
LOG_DIR=${TMT_TEST_DATA:-/var/tmp/bink-test-data}/bink-logs

NODE_MAKE_ARGS=(KUBE_MINOR="$KUBE_MINOR" FEDORA_VERSION="$FEDORA_VERSION")

node_make() {
    make -s -C "$BINK_SRC/node-images/fedora" "$@" "${NODE_MAKE_ARGS[@]}"
}

collect_logs() {
    mkdir -p "$LOG_DIR"
    for dir in /tmp/bcvk-logs*; do
        [ -d "$dir" ] && cp -r "$dir" "$LOG_DIR/" 2>/dev/null || true
    done
    podman images > "$LOG_DIR/podman-images.txt" 2>&1 || true
    df -h > "$LOG_DIR/disk.txt" 2>&1 || true
    free -h > "$LOG_DIR/memory.txt" 2>&1 || true
    dmesg > "$LOG_DIR/host-dmesg.txt" 2>&1 || true
    journalctl --no-pager -b > "$LOG_DIR/host-journal.log" 2>&1 || true
    ausearch -m AVC -ts boot > "$LOG_DIR/avc.log" 2>&1 || true
}
