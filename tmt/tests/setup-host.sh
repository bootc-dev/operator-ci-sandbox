#!/bin/bash
# Host checks and bink checkout. The host is treated like a stock Fedora
# workstation: SELinux enforcing, no GHA runner workarounds.

. ./lib.sh
set -x

uname -a
nproc
free -h
df -h /
systemd-detect-virt || true
getenforce || true
podman --version

if [ ! -e /dev/kvm ]; then
    echo "/dev/kvm not available on this host; the disk image build needs it" >&2
    exit 1
fi
ls -la /dev/kvm

echo 1 > /sys/kernel/mm/ksm/run
echo 5000 > /sys/kernel/mm/ksm/pages_to_scan

rm -rf "$BINK_SRC"
git init -q "$BINK_SRC"
git -C "$BINK_SRC" remote add origin "$BINK_REPO"
git -C "$BINK_SRC" fetch -q --depth 1 origin "$BINK_REF"
git -C "$BINK_SRC" checkout -q FETCH_HEAD
git -C "$BINK_SRC" log -1 --oneline
