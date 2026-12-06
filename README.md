# UniXNU-<device>

> Template repository for onboarding a new Qualcomm Snapdragon device to the **VeloXNU** & **UniXNU** ecosystem (`unixnu` GitHub topic).

## Quickstart

1. Click **Use this template** on GitHub to create `UniXNU-<your_board>`.
2. On a rooted stock Android session of your target device, run the read-only harvester:
   ```sh
   adb push harvester/veloxnu-android-harvester.sh /data/local/tmp/
   adb shell su -c "sh /data/local/tmp/veloxnu-android-harvester.sh /sdcard/veloxnu-harvest"
   adb pull /sdcard/veloxnu-harvest.tar.gz .
   ```
3. Inspect the captured `active.dtb`, `iomem.txt`, `panel.txt`, `partitions.txt`, and `firmware-sha256.txt` to populate:
   - `board.toml` (replace `REQUIRED_*` fields)
   - `dts/board.dts` (memory ranges, reserved regions, panel & peripherals)
   - `proprietary-files.txt` (SHA-256 inventory; never commit vendor binaries)
   - `velobench-adapter-template/config.example.yaml` (for brick-safe HIL testing in `VeloBench`)
4. Add the `unixnu` topic to your GitHub repository settings once ready.

## Mandatory Safety Rules

- Never flash (`fastboot flash` / `fastboot erase`) or upload Firehose (`05c6:9008`) loaders.
- Always keep Guard Watchdog (`WDT_BARK_MS=30000`, `WDT_BITE_MS=45000`) active.
- Never commit Apple IPSW/kernelcache/trustcache or vendor firmware `.bin`/`.mbn`/`.mdt` files.

## License

`BSD-2-Clause-Patent` — see [LICENSE](LICENSE).
