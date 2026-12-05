# PS4 Host 9.00 - 14.02

Local and Pages host for PlayStation 4 firmware **9.00 through 14.02**.
Uses the **Wobkot** chain, then loads **GoldHEN**.

## Live host

https://x-f1reball-x.github.io/ps4-jb/

## Payload

- **GoldHEN** (`src/ps4/payload.bin`, 298776 bytes)

## How to use

1. Fully power on the console (not Rest Mode).
2. Open the PS4 browser to the live URL (or your LAN host).
3. Wait for the on-screen stages to finish.
4. On success GoldHEN loads.

## Local hosting

```powershell
.\start-host.ps1
```

HTTP on port **8080**. On the PS4 browser: `http://<your-pc-lan-ip>:8080/`

## Credits

- **Karo Sharifi / Wobkot** - host chain used here
- **SiSTR0 / GoldHEN team** - GoldHEN
- **X-F1REBALL-X** - this host packaging

## Disclaimer

For consoles you own. Use at your own risk.

## License

GNU Affero General Public License v3.0. See `LICENSE`.
