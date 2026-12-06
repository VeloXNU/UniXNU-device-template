#!/system/bin/sh
# VeloXNU Read-Only Android Hardware Harvester
# Runs on rooted stock Android (/system/bin/sh, Magisk/KernelSU, or TWRP).
# Collects SoC, DTB, /proc/iomem, DRM/DSI panel info, UFS partition geometry,
# and /vendor/firmware SHA-256 inventory without modifying the device.

set -eu

BOARD="$(getprop ro.product.board 2>/dev/null || getprop ro.product.device 2>/dev/null || uname -n || echo qcom)"
BOARD="$(echo "$BOARD" | tr -cd 'A-Za-z0-9_.-')"
[ -n "$BOARD" ] || BOARD="qcom"

OUT_DIR="${1:-/sdcard/veloxnu-harvest-${BOARD}}"
mkdir -p "$OUT_DIR"

echo "=== VeloXNU Android Hardware Harvester ($BOARD) ==="
{
  echo "board=$BOARD"
  echo "device=$(getprop ro.product.device 2>/dev/null || true)"
  echo "model=$(getprop ro.product.model 2>/dev/null || true)"
  echo "platform=$(getprop ro.board.platform 2>/dev/null || true)"
  echo "soc_model=$(getprop ro.soc.model 2>/dev/null || true)"
  echo "hardware=$(getprop ro.hardware 2>/dev/null || true)"
} > "$OUT_DIR/device.txt"

if [ -r /sys/firmware/fdt ]; then
  cat /sys/firmware/fdt > "$OUT_DIR/active.dtb"
  echo "[OK] /sys/firmware/fdt ($(wc -c < "$OUT_DIR/active.dtb") bytes)"
else
  echo "[WARN] /sys/firmware/fdt unreadable (run as root)" >&2
fi

for f in /proc/iomem /proc/meminfo /proc/cmdline /proc/interrupts; do
  if [ -r "$f" ]; then
    cat "$f" > "$OUT_DIR/$(basename "$f").txt"
    echo "[OK] $f"
  fi
done

# Display panel & DRM connectors
{
  for p in /sys/class/drm/*/modes /sys/class/drm/*/enabled /sys/kernel/debug/dri/*/summary; do
    [ -r "$p" ] && echo "--- $p ---" && cat "$p" 2>/dev/null || true
  done
} > "$OUT_DIR/panel.txt" 2>/dev/null || true

# UFS geometry & userdata partition LBA
{
  ls -l /dev/block/by-name 2>/dev/null || true
  for b in /sys/block/sd*/queue/logical_block_size /sys/block/sd*/queue/physical_block_size; do
    [ -r "$b" ] && echo "$b=$(cat "$b")" || true
  done
} > "$OUT_DIR/partitions.txt" 2>/dev/null || true

# Firmware SHA-256 inventory (metadata only; no binaries copied)
if command -v sha256sum >/dev/null 2>&1; then
  {
    for fwdir in /vendor/firmware /vendor/firmware_mnt/image; do
      if [ -d "$fwdir" ]; then
        find "$fwdir" -maxdepth 3 -type f 2>/dev/null | sort | xargs -r sha256sum 2>/dev/null || true
      fi
    done
  } > "$OUT_DIR/firmware-sha256.txt"
  echo "[OK] firmware SHA-256 inventory"
fi

if command -v tar >/dev/null 2>&1; then
  TAR_OUT="${OUT_DIR}.tar.gz"
  tar -czf "$TAR_OUT" -C "$(dirname "$OUT_DIR")" "$(basename "$OUT_DIR")" 2>/dev/null && \
    echo "[OK] Archive ready: $TAR_OUT" || true
fi
echo "Done."
