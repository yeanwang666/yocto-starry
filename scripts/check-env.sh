#!/usr/bin/env bash
set -euo pipefail

FAIL=0

function check_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "$1 missing"
    FAIL=1
  else
    echo "$1 ok"
  fi
}

check_cmd bitbake || true
check_cmd dtc || true
check_cmd qemu-system-aarch64 || true
check_cmd crosvm || true
check_cmd cargo || true

if [[ -x /opt/toolchain-musl-aarch64/bin/aarch64-linux-musl-gcc ]]; then
  echo "musl toolchain ok"
else
  echo "musl toolchain missing at /opt/toolchain-musl-aarch64/bin"
  FAIL=1
fi

BLCONF=${1:-"build/conf/bblayers.conf"}
if [[ -f "$BLCONF" ]]; then
  if grep -q "meta-starryos" "$BLCONF" && grep -q "meta-openembedded/meta-oe" "$BLCONF"; then
    echo "bblayers ok"
  else
    echo "bblayers missing meta-starryos or meta-oe"
    FAIL=1
  fi
else
  echo "bblayers.conf not found at $BLCONF"
  FAIL=1
fi

if [[ "$FAIL" -ne 0 ]]; then
  exit 1
fi
echo "env check passed"

