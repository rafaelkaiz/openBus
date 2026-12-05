# openBus on the Mac (Swift launcher)

## How it is put together

- **The game** is the same Rust library as everywhere (`crates/omsi-app`, `openbus_game`),
  built as a static library for the Mac (`scripts/build-apple.sh rust macos`) and linked
  into a Swift app (`apple/`).
- **The app** is the launcher (`apple/macOS/OpenBusApp.swift`); the game program `openbus`
  lies beside it in `Contents/MacOS` and runs every drive as a process of its own, as the
  launcher starts it on the other computers. The app's own program is `openBus-Mac`: a
  Mac's disk does not tell `openBus` from `openbus`, and the game took its place.
- **The launcher** (`apple/Shared`) is SwiftUI in the look and structure of the desktop
  launcher (`launcher/ui`): neutral graphite surfaces without outlines, one amber accent,
  Inter for every text (`apple/Resources/Fonts`, with its licence), radius 8 for cards and 6
  for controls. It is only a view: what it knows and does is the game launcher's own
  `launcher::state::State`, read and changed through `apple_bridge.rs`
  (`openbus_bridge(cmd, json)`). The bus preview is drawn by the game's renderer (the
  launcher's showroom, off the screen), the Drive page's map from the same data the game's
  city map uses (`mapview::overview`).
- **Layouts**: the desktop launcher's sidebar (Drive, Multiplayer, Profile, Mods, Settings,
  Controls; Running games, Tutorials, Setup; the driver at the foot), icons only below 1040
  points. A small window gets a layout of its own (`PhoneLauncher.swift`): a rail of icons
  (Drive, Multiplayer, Profile, Mods, Settings, More); Drive is the bus with the destination
  sign and Start over it and the duty as grouped rows, each opening a sheet. The desktop
  Drive page: the Map, Bus, Duty, Time and weather and On the road cards beside the Summary
  (destination sign, Start the duty) and Continue; the map and bus pickers are sheets. The
  window's size decides, so resizing it changes the layout as it changes.
- **Cross-Platform Launcher** (Settings → General, and Setup): the launcher drawn by the game
  instead, as on Windows and Linux. Its own Settings → General switches back. The setting
  is `cross_platform_launcher` in `settings.cfg`.

## Files

As on every computer: `~/.openbus`, the content folder beside the app or
`~/.openbus/content`.

## Building

Needs Xcode 26, Rust and XcodeGen (`brew install xcodegen`).

```sh
scripts/build-apple.sh mac                 # dist/apple/openBus.app
scripts/build-apple.sh project             # apple/openBus.xcodeproj to work in Xcode
OPENBUS_TEAM_ID=XXXXXXXXXX scripts/build-apple.sh mac-store  # Mac App Store
scripts/build-apple.sh shots <dir> 1440x880 drive settings    # the launcher's pages as PNG
```

The Xcode project builds the Rust library itself before the Swift sources (a build phase
calling `scripts/build-apple.sh rust-for-xcode`).

## Releasing (to do once)

1. Apple Developer: an App ID `io.github.rafaelkaiz.openbus`; for LAN sessions found by
   broadcast also *Multicast Networking* (Apple grants it on request).
2. App Store Connect: the app record (macOS), and an API key (Users and Access →
   Integrations, role App Manager) for the CI.
3. GitHub secrets `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`; then
   the *Apple* workflow (`.github/workflows/apple.yml`, started by hand) builds the
   notarised Mac app and the Mac App Store package, and uploads the latter with `upload`.

App Store builds never look for or install updates (`updater::STORE_BUILD`): the store does.

## Open points

- The Mac App Store build runs in the sandbox: the game program inherits it
  (`openbus-game-AppStore.entitlements`); the OMSI 2 folder chosen in the launcher must be
  passed on to it (a bookmark it resolves itself) - not done yet.
- The Swift launcher has no key-binding editor (the Cross-Platform Launcher's Controls page
  edits the same file) and no update dialog for the Developer ID Mac build yet.
- The Swift launcher's texts are English; the game launcher's translations
  (`crates/omsi-app/locales/app.yml`) are to be turned into a string catalog.
