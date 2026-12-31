# Security review

Reviewed 31 December 2026, against upstream commit `a34b2c9` (September 2024). All scripts were read in full. No sign of malicious code was found.

## Fixed on this branch

| Severity | Problem | Fix |
|---|---|---|
| Critical | `fake-registration-server.py` put the device ID from a web request straight into a shell command, as root. Anyone in range of the open `vtrust-flash` Wi-Fi could run commands on the computer. Confirmed by a local test. | IDs must be letters and digits, and no shell is used. |
| High | `install_prereq.sh` installed unpinned Python packages as root, one of them from the tip of another GitHub repo. | Pinned versions with checksums in a local venv. `sslpsk` is built from a reviewed copy in `vendor/`. |
| High | The bundled Tasmota 9.2.0 (December 2020) is in the affected range for CVE-2026-119755 and CVE-2026-119756. | Removed, along with the old ESPurna build. |
| Medium | Mosquitto accepted anonymous connections on every network interface. | Listens on `10.42.42.1` only. |
| Medium | The scripts turned the computer's firewall off and left it off. | They stop with a message instead. |
| Medium | Nothing stopped the tool running on a Docker or Home Assistant host, where flashing Wi-Fi clients could reach the home network. | It refuses to run if traffic forwarding is on. |
| Medium | The web server ran in debug mode, which shows internal errors to clients. | Debug is off. |
| Low | Device discovery listened on every interface. | Limited to the flashing Wi-Fi. |
| Low | Firmware files were not checked before flashing. | Only files matching `files/SHA256SUMS` are offered. |
| Low | Backups and logs, which can hold old Wi-Fi details, were readable by other users. The plug could also choose the backup's file name. | Private permissions and a fixed name. |
| Low | One stalled connection could block the encrypted server. | 10 second timeout. |
| Low | The Docker setup used an unsupported Alpine release with full host privileges. | Removed. |

`vendor/sslpsk` comes from `drbild/sslpsk` commit `d88123a`. It has one code change, because Python 3.12 removed `ssl.wrap_socket()`.

## Remaining risks

- **`files/upgrade.bin` is prebuilt.** It is the temporary firmware that runs on the plug. Its source (`vtrust-de/esp8266-ota-flash-convert`) was read and is clean. The file's text and embedded bootloader match that source, but it has not been rebuilt to prove the rest matches.
- **The flashing Wi-Fi has no password.** The method depends on that. It is limited to four clients.
- **The tool runs as root.** Use a clean SD card with no other network connection while flashing, and wipe the card afterwards.

## Testing

Tested on macOS with Python 3.14: the command injection before and after the fix, normal activation, the firmware download, an encrypted PSK connection with a binary device identity, and the checksum gate.

Not tested yet: the full process on Linux, or with a real plug.
