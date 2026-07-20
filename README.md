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
- `keep display on` also blocks the screen from sleeping.

## How it works

One IOKit power assertion (`IOPMAssertionCreateWithName`) —
`PreventUserIdleDisplaySleep` when "keep display on", else
`PreventUserIdleSystemSleep`. An optional timer auto-releases it.

Files: `Sources/App.swift` (menu bar), `CaffeineManager.swift` (assertion +
timer), `ContentView.swift` (UI), `Duration.swift` (presets).
