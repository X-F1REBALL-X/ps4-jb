# PS4 Host

Static WebKit host for PS4 **9.00 - 14.04** (GitHub Pages or local), with offline AppCache support.

| Firmware | How it runs | Entry |
|---|---|---|
| **9.00 - 14.04** | Static WebKit host (GitHub Pages or local) | `host/` |

## 9.00 - 14.04 (live host)

https://x-f1reball-x.github.io/ps4-jb/

1. Fully power on the console (not Rest Mode).
2. Open the PS4 browser to the live URL.
3. Press **Start** and wait for the stages.
4. On success GoldHEN loads. On 9.00 - 14.02 the welcome screen shows; on 14.04 the page stays on the finished state.

The page uses AppCache (`host/cache.appcache`), so after the first load its files are cached on the console for offline use.

Payload: GoldHEN v2.4b19 (`host/src/ps4/payload.bin` for 9.00 - 14.02, `host/bin/goldhen_1404.bin` for 14.04; 324984 bytes each).

Local: `.\start-host.ps1` then open the printed `http://` URL on the console.

## 14.04 alternative (optional PC host)

`host-1404/` is an optional local PC server for 14.04. It is not required: 14.04 also works from the live host above.

Windows, no Python install needed. Pick one:

1. **One-line PowerShell command.** Open PowerShell and paste:

   ```powershell
   irm https://raw.githubusercontent.com/X-F1REBALL-X/ps4-jb/master/run-1404.ps1 | iex
   ```

2. **Download and double-click.** Get [START-1404.bat](https://raw.githubusercontent.com/X-F1REBALL-X/ps4-jb/master/START-1404.bat) and double-click it. If the browser shows it as text instead of downloading, use Right-click -> Save link as. From a downloaded or cloned repo, just double-click `START-1404.bat`.

Either way the server starts and prints the URL to open on the PS4. If Windows SmartScreen warns about the downloaded `.bat`, choose **More info** -> **Run anyway**.

Manual, Mac or Linux: run `python3 serve_1404.py` inside `host-1404/`, or `.\start-host-1404.ps1` on Windows (needs Python 3).

On the console:

1. Fully power on the console (not Rest Mode). Cold boot between attempts.
2. Start the host on the PC (above).
3. On the PS4 browser open `http://<pc-ip>:1992/index.html`.
4. Wait until the button says **JB**, then press it once.
5. Do not Refresh and do not go Back during the run.

Files are under `host-1404/`, based on [saudid0s/1404hen](https://github.com/saudid0s/1404hen). Details and hashes: `host-1404/README-1404.md`.

Payload: GoldHEN v2.4b19 (`host-1404/patches/goldhen_2.4b19.bin`, 324984 bytes), loaded in place of HEN. GoldHEN v2.4b19 is not an official 14.04 build, but it has been verified working on 14.04 hardware.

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
