# EarnTick

A macOS menubar app that shows your real-time earnings ticking up, second by second.

Enter your annual compensation and watch what you've earned today, this month, or this year — live in your menubar.

## Features

- **Live menubar ticker** — compact earnings display always visible in your menubar
- **Multiple compensation types** — base salary, annual bonus, and RSU grants with custom vesting schedules
- **Three time views** — switch between today, this month, and this year
- **Workday-aware** — salary counts only on weekdays; weekends show a friendly pause message
- **RSU pro-rata tracking** — smoothly interpolates between vesting dates so your counter never stops
- **Private mode** — one-click toggle to hide earnings during screen sharing
- **6 currencies** — USD, EUR, GBP, CAD, JPY, CNY with locale-aware formatting
- **No account needed** — all data stays local on your Mac

## Requirements

- macOS 14 (Sonoma) or later
- Xcode 15+ or Swift 5.9+

## Build & Run

```bash
swift build
swift run EarnTick
```

Or open `EarnTick.xcodeproj` in Xcode and hit Run.

## How It Works

1. Click the menubar icon and enter your annual salary
2. Optionally add bonus and RSU grants via the **Advanced** settings
3. Your earnings tick up in real time — in the menubar and in the main window

The counter uses ~261 workdays/year for salary and bonus calculations, and linearly interpolates RSU value between vesting dates.

## License

MIT
