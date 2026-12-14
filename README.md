<img src="icon.png" width="128" alt="Signpost icon">

# Signpost

A tiny native macOS app that asks where every link should go. Set it as your default browser, and whenever you click a link, a small popup appears right at your mouse pointer so you can pick the browser to open it in.

## Features

- Popup with the icons of your chosen browsers, with the link's domain on top
- Pick by clicking, pressing **1, 2, 3 …**, or the browser's first letter
- **Esc** or a click outside cancels
- Settings (double-click the app): choose which browsers to offer, set their order with ↑ ↓, make Signpost your default browser
- Newly installed browsers show up in the settings automatically
- With only one browser selected, links open there directly
- No Dock icon; quits after you choose

## Build

Requires macOS 13 or later and the Xcode Command Line Tools (`swiftc`).

```bash
./build.sh
cp -R build/Signpost.app ~/Applications/
```

The app icon is drawn in code by `icon.swift`; `build.sh` renders it.

Then double-click Signpost and choose "Set as Default Browser".

## License

MIT – see [LICENSE](LICENSE).

© 2026 timmelsjoch SW productions
