# Live Memory Tester Next

An Unraid plugin that tests your RAM without rebooting, using [memtester](https://pyropus.ca/software/memtester/). Start a test from **Settings > Utilities > Live Memory Tester Next**, watch its output, and get a notification when it finishes. The footer shows when a test is running.

This is a maintained fork of [Live Memory Tester](https://github.com/desertwitch/memtester-unRAID) by desertwitch, who ended support on 30.11.2026. All credit for the original goes to them.

**It cannot test all of your memory** (the running system is using some of it), so it does not replace a full [MemTest86](https://www.memtest86.com/) run. Testing a lot of memory can starve the server; stop the array first if you can.

## Install

**Plugins > Install Plugin**, paste:

```
https://raw.githubusercontent.com/joshmans/unraid-memtester-next/main/memtester-next.plg
```

If you have the original installed, you can remove it. The two do not share files.

## Development

```
tests/run.sh             # needs Linux with bash, flock and php
./build.sh 2026.12.25
```

Releases are made by bumping the top heading of `CHANGELOG.md` in a pull request.

`vendor/memtester` is memtester 4.6.0 as built and patched by desertwitch for the original plugin (GPL-2.0; patches in `vendor/patches`, source at the link above).

## License

GPL-2.0, as the original. See `LICENSE`.
