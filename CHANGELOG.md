# Changelog

All notable changes to DuckNet and its browser Stagno. Versions follow [Semantic Versioning](https://semver.org):
patch for fixes, minor for new features, major for breaking changes (while below 1.0,
breaking changes bump the minor version).

## [0.11.0] - 2026-12-14

- **A fresh look for every screen.** Bigger text and bigger buttons and click targets, easier to read and to hit.
- Empty lists and pages now say what goes there and how to add the first item, instead of showing a blank space.
- Dialog buttons always stay visible, even when the dialog is taller than the window.
- Every screen fits small laptop screens (1366x768) and narrow windows.
- Stagno: the start page form is styled like the rest of the suite, with the suite colours and font.

## [0.10.0] - 2026-12-09

- **Stagno is now written in Rust.** It shows pages with the system web engine (WebKitGTK on Linux, WebView2 on Windows) instead of a bundled Chromium, so the download is a fraction of the size and it opens faster. Tabs, history, bookmarks, the address bar and the error pages with their memes work as before, and `duck://` links still open with it.
- The DuckNet server is unchanged (still Python).

## [0.9.0] - 2026-11-27

### Changed
- **DNS over HTTPS.** Stagno and `ducknet get` now ask `https://dns.quezka.uk/dns-query` (RFC 8484), which runs behind a Cloudflare tunnel: the DNS opens no port at home, its answers are encrypted, and the home address no longer sits in a public record. A plain host name in the settings still uses DNS over UDP. Saved settings that pointed at the old `dns.quezka.uk` move to the new address by themselves.
- `ducknet host` finds the relay by itself (it asks the DNS for its own name); `--relay` still overrides it.
- Server: `ducknet dns --doh-port` serves DNS over HTTPS; `ducknet-ddns` only follows the home address, no Cloudflare token needed any more.

## [0.8.1] - 2026-11-14

- **New Stagno icon**, drawn like every other Quezka app: the same rounded square in its own plain colour with a white symbol.

## [0.8.0] - 2026-11-04

### Changed
- The icons are Material Symbols now: outlined, and filled for what is selected.

## [0.7.0] - 2026-11-04

### Changed
- A new look: Material 3 shapes and tonal colours, and the Manrope typeface. A flick on a trackpad now keeps gliding; a mouse wheel works as before.

## [0.6.0] - 2026-11-04

- New status code **418 SONO-UNA-TEIERA**: ask any site for `/caffe`, `/coffee`, `/teiera` or `/teapot` (unless it has a page with that name). There is a meme too.
- Server: `ducknet-ddns` follows the home's public address when it changes, and with a Cloudflare token keeps the `dns.quezka.uk` record up to date.

## [0.5.0] - 2026-11-04

- New status code **104 PAPERA-IN-PERMESSO**: put a file named `.permesso` in a site's folder and the duck answers 104 to every request until you remove it. Stagno shows the page, and there is a new meme.

## [0.4.0] - 2026-10-13

- Stagno can update itself: "Check for updates…" in the menu, and an automatic check about once a day. It asks your permission the first time (and there is a switch in Settings). Updates come from the GitHub releases, are checked against their SHA-256, and install through `pkexec apt` on Linux or silently with the setup on Windows; other copies are pointed to the download page.

## [0.3.1] - 2026-10-13

- Fix: the host could silently stop answering (its tasks were garbage-collected on some Python versions), so pages showed as offline.
- Fix: Stagno cleans up its web pages before its profile when it closes (no crash or warning at exit).
- Add the GPL-3.0 licence file.

## [0.3.0] - 2026-10-13

- Stagno is now installable: a `.deb` for Debian and Ubuntu, and a Windows setup wizard (per user, no admin needed). Both register Stagno as the program for `duck://` links.

## [0.2.0] - 2026-10-13

- Stagno, the DuckNet browser: native Qt window with tabs, light and dark theme, English, Italian and Russian, and generated memes. It only opens `duck://` and never regular web pages.

## [0.1.0] - 2026-10-13

- DuckNet: the DUCK/1 protocol, the DNS server for `.duck` names, the relay with reverse tunnels, the host that publishes a folder, and the `ducknet` command.
