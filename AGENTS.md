# Device Porting Agent Guidelines

1. Follow the [VeloXNU 5-Stage Porting Ladder](https://github.com/VeloXNU/.github/blob/main/PORTING-GUIDE.md).
2. Keep board policy in `board.toml` and `dts/board.dts`; do not hardcode GPIOs, serials, or host paths in C/C++ drivers.
3. Never commit proprietary binaries (`proprietary-files.txt` only) or personal device serials.
4. Keep `WDT_BARK_MS=30000`, `WDT_BITE_MS=45000`, and `fastboot boot`-only testing.
