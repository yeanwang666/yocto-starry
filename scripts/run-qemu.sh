#!/usr/bin/env bash
set -euo pipefail

KERNEL_BIN=${1:-""}
DTB_FILE=${2:-""}
ARCH=${STARRYOS_ARCH:-"aarch64"}
PLATFORM=${STARRYOS_PLATFORM:-"qemu"}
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

case "$ARCH" in
  aarch64)
QEMU_BIN="qemu-system-aarch64"; CPU_OPTS="-cpu cortex-a57"; CONSOLE_OPTS="-append \"console=ttyAMA0 earlycon init=/bin/sh\"" ;;
  x86_64)
    QEMU_BIN="qemu-system-x86_64"; CPU_OPTS=""; CONSOLE_OPTS="-append \"console=ttyS0 earlyprintk\"" ;;
  riscv64)
    QEMU_BIN="qemu-system-riscv64"; CPU_OPTS="-cpu rv64"; CONSOLE_OPTS="-append \"console=ttyS0 earlycon\"" ;;
  *) echo "unsupported arch: $ARCH"; exit 1 ;;
esac

$QEMU_BIN \
  -nographic \
  -machine virt \
  $CPU_OPTS \
  -m 512M \
  -kernel "$KERNEL_BIN" \
  -dtb "$DTB_FILE" \
  $CONSOLE_OPTS
