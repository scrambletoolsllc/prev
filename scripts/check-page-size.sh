#!/usr/bin/env bash
# Checks that ELF files load on a kernel with 16 KB pages, as the
# Raspberry Pi 5's and some other ARM kernels use: the kernel can only map
# a segment aligned to its page size or more, so a binary aligned for 4 KB
# pages fails to start there.
#
#   scripts/check-page-size.sh FILE...
set -euo pipefail

status=0
for file in "$@"; do
  aligns=$(readelf -lW "$file" | awk '$1 == "LOAD" { print $NF }' | sort -u)
  if [ -z "$aligns" ]; then
    echo "$file: no LOAD segments" >&2
    status=1
    continue
  fi
  ok=1
  for align in $aligns; do
    if ((align < 0x4000)); then
      echo "$file: a segment aligned to $align, below 16 KB" >&2
      ok=0
      status=1
    fi
  done
  if [ "$ok" = 1 ]; then
    echo "$file: loads with 16 KB pages"
  fi
done
exit "$status"
