#!/usr/bin/env bash
set -euo pipefail

KERNEL_BIN=${1:-""}
DTB_FILE=${2:-""}
ARCH=${STARRYOS_ARCH:-"aarch64"}
PLATFORM=${STARRYOS_PLATFORM:-"crosvm"}
MACHINE=${MACHINE:-"${PLATFORM}-${ARCH}"}

if [[ -z "$KERNEL_BIN" || -z "$DTB_FILE" ]]; then
  CANDIDATES=(
    "tmp/work/*/*/image/boot"
    "tmp/deploy/images/${MACHINE}"
  )
  for d in "${CANDIDATES[@]}"; do
    if ls $d/starryos-kernel.bin >/dev/null 2>&1; then
      KERNEL_BIN=$(ls $d/starryos-kernel.bin | head -1)
    fi
    if ls $d/starryos-${PLATFORM}-${ARCH}.dtb >/dev/null 2>&1; then
      DTB_FILE=$(ls $d/starryos-${PLATFORM}-${ARCH}.dtb | head -1)
    fi
  done
fi

if [[ -z "$KERNEL_BIN" ]]; then echo "kernel bin not found"; exit 1; fi
if [[ -z "$DTB_FILE" ]]; then echo "dtb not found"; exit 1; fi

crosvm run --disable-sandbox \
  --serial type=stdout,stdin \
  --memory 512 \
  --cpus 1 \
  --params "console=ttyS0 init=/bin/sh" \
  --no-smt \
  --device-tree "$DTB_FILE" \
  "$KERNEL_BIN"
