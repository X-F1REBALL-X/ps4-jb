# PS4 Host

Static WebKit host for PS4 **9.00 - 14.04** with offline AppCache support.

## Live Host

https://x-f1reball-x.github.io/ps4-jb/

1. Fully power on the console (not Rest Mode).
2. Open the PS4 browser to the live URL.
3. Press **Start** and wait for the stages.
4. On success GoldHEN loads. On 9.00 - 14.02 the welcome screen shows; on 14.04 the page stays on the finished state.

The page uses AppCache (`host/cache.appcache`), so after the first load its files are cached on the console for offline use.

Payload: GoldHEN v2.4b19 (`host/src/ps4/payload.bin` for 9.00 - 14.02, `host/bin/goldhen_1404.bin` for 14.04; 324984 bytes each).

## Credits

- **ufm42** - Wobkot exploit chain (9.00 - 14.02)
- **saudid0s / SaudiDos** - 14.04 exploit work
- **Mansour** - 14.04 kernel work credited upstream
- **SiSTR0 / GoldHEN team** - GoldHEN / HEN payloads
- **X-F1REBALL-X** - host packaging and UI

## Disclaimer

For consoles you own. Use at your own risk.

## License

GNU Affero General Public License v3.0. See `LICENSE`.
