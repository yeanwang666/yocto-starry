#!/usr/bin/env bash
set -euo pipefail

IMAGES=(starryos-minimal-image starryos-secure-image starryos-release-image starryos-test-image)
MACHINES=(
  crosvm-aarch64
  qemu-aarch64
  crosvm-x86_64
  qemu-x86_64
  crosvm-riscv64
  qemu-riscv64
)

build_one() {
  local machine=$1
  local image=$2
  echo "[BUILD] MACHINE=${machine} IMAGE=${image}"
  MACHINE=${machine} bitbake ${image}
}

for m in "${MACHINES[@]}"; do
  for img in "${IMAGES[@]}"; do
    build_one "$m" "$img"
  done
done
