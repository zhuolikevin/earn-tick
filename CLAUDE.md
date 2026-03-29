# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

EarnTick is a native macOS menubar app that displays real-time earnings based on compensation (salary, bonus, RSU grants). Built with Swift 5.9+ and SwiftUI, targeting macOS 14+. No external dependencies.

## Build & Run

```bash
# Build with Swift Package Manager (primary build system)
cd /Users/kevinli/repos/earn-tick
swift build

# Run
swift run EarnTick

# Build with Xcode
xcodebuild -project EarnTick.xcodeproj -scheme EarnTick build
```

Tests directory exists at `EarnTickTests/` but has no tests yet.

## Architecture

**MVVM pattern** with SwiftUI, organized as `Models/`, `ViewModels/`, `Views/`, `Utilities/`.

### Key design decisions

- **Dual UI surfaces**: The app runs as both a MenuBarExtra (persistent menubar ticker) and a Window (main settings/display). Both share a single `EarningsViewModel` via SwiftUI `@Environment`.
- **Timer-driven reactivity**: A 1-second `Timer` increments a `tick` property. Computed properties access `_ = tick` to register as dependencies, ensuring per-second UI updates without manual observation.
- **Workday-aware salary math**: Salary/bonus earnings use ~261 workdays/year and exclude weekends at the per-day level. RSU vesting uses calendar dates (not workdays).
- **RSU pro-rata interpolation**: Between vesting dates, `RSUGrant.liveValue(asOf:)` linearly interpolates the next tranche's value, giving a smooth real-time counter.
- **Persistence**: All state is stored in `UserDefaults` with `didSet` observers on the view model. RSU grants are JSON-encoded.
- **LSUIElement**: `Info.plist` sets `LSUIElement: true` so the app runs without a Dock icon by default.
- **App Sandbox**: Enabled via entitlements (no network, no file access needed).
