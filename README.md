# Caffeinated

Minimal macOS menu-bar app to keep your Mac awake. No dependencies, ~210 KB.

## Build

```sh
./build.sh          # → build/Caffeinated.app
```

Install: drag `build/Caffeinated.app` into `/Applications`.
Auto-start: System Settings → General → Login Items → add Caffeinated.

## Use

Coffee-cup icon in the menu bar. Click it, then **tap the cup** to caffeinate.
- Duration row picks how long (`∞`, 15m … 4h). Change it live while active.
- `Keep display on` also blocks the screen from sleeping.
- `Keep awake with lid closed` keeps the Mac running when you shut the lid.
  Reliable only on AC power — macOS may still sleep on battery. Overrides
  "keep display on" (the screen always sleeps when the lid is shut).

On launch the app checks GitHub for a newer release; if there is one, an
"Update available" link appears in the popover.

## How it works

One IOKit power assertion (`IOPMAssertionCreateWithName`):
`PreventSystemSleep` for lid-closed mode, else `PreventUserIdleDisplaySleep`
("keep display on") or `PreventUserIdleSystemSleep`. An optional timer
auto-releases it.

Files: `Sources/App.swift` (menu bar + launch update check),
`CaffeineManager.swift` (assertion + timer), `ContentView.swift` (UI),
`Duration.swift` (presets), `UpdateChecker.swift` (GitHub release check).
