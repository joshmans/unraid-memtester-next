# Live Memory Tester Next

## 2026.12.25

First release of this fork of desertwitch's [Live Memory Tester](https://github.com/desertwitch/memtester-unRAID), whose support ended on 30.11.2026. It installs under its own name, so it does not collide with the original.

Fixed:

- Two tests could be started at once, and the second overwrote the first one's logs.
- "Detailed error output", "Notification", and the starting point and target device could carry over from an earlier run after being switched off or cleared.
- A large log (a bad module can write gigabytes) was read whole on every refresh, so the panel stopped loading. The last 256 KiB are shown now.
- Stop and Kill ended every process named `memtester` on the server, not only this plugin's.
- The footer added another click handler every ten seconds.
- File sizes did not return to zero after Clear Logs.
- Bad input was passed to memtester as it was. It is now checked and refused with a reason.
- Downloads are verified with SHA-256 instead of MD5.
