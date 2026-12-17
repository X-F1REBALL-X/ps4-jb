# PS4 Host

Two hosts in this repo:

| Firmware | How it runs | Entry |
|---|---|---|
| **9.00 - 14.02** | Static WebKit host (GitHub Pages or local) | `host/` |
| **14.04** | PC Python one-button GoldHEN server | `host-1404/` |

## 9.00 - 14.02 (live host)

https://x-f1reball-x.github.io/ps4-jb/

1. Fully power on the console (not Rest Mode).
2. Open the PS4 browser to the live URL.
3. Press **Start** and wait for the stages.
4. On success GoldHEN loads and the welcome screen shows.

Payload: GoldHEN v2.4b19 (`host/src/ps4/payload.bin`, 324984 bytes).

Local: `.\start-host.ps1` then open the printed `http://` URL on the console.

## 14.04 (PC host)

Needs Python 3 on a PC on the same network as the console.

1. Fully power on the console (not Rest Mode). Cold boot between attempts.
2. On the PC run `.\start-host-1404.ps1`.
3. On the PS4 browser open `http://<pc-ip>:1992/index.html`.
4. Wait until the button says **JB**, then press it once.
5. Do not Refresh and do not go Back during the run.

Files are under `host-1404/`, based on [saudid0s/1404hen](https://github.com/saudid0s/1404hen). Details and hashes: `host-1404/README-1404.md`.

Payload: GoldHEN v2.4b19 (`host-1404/patches/goldhen_2.4b19.bin`, 324984 bytes), loaded in place of HEN. GoldHEN v2.4b19 is not an official 14.04 build, so the first press on hardware is the test.

## Credits

- **ufm42** - Wobkot exploit chain (9.00 - 14.02)
- **saudid0s / SaudiDos** - 14.04 one-button HEN host
- **Mansour** - 14.04 kernel work credited upstream
- **SiSTR0 / GoldHEN team** - GoldHEN / HEN payloads
- **X-F1REBALL-X** - host packaging and UI

## Disclaimer

For consoles you own. Use at your own risk.

## License

GNU Affero General Public License v3.0. See `LICENSE`.
Upstream `host-1404/` files keep the notices from saudid0s/1404hen.
