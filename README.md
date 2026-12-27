# Verve — Social Banking Super App

A complete, offline-ready Flutter Android app built from the Verve Stitch design system, pairing peer-to-peer messaging with instant UPI transfers, festive Shagun gifts, Savings Vaults, local merchant perks, and a social photo feed.

## Download APK
Grab the latest `verve-release.apk` from the [Releases](../../releases/latest) page.

- **Package:** `app.verve.verve_app`
- **Version:** `1.0.0`
- **ABIs:** `arm64-v8a`, `armeabi-v7a`, `x86_64`

## Features
- **Chats & Requests:** Live balance pill toggle, search across friends/merchants/UPI IDs, unread counters, verified merchant badges, and actionable payment/Shagun requests.
- **Chat & Transfer Thread:** Squircle message bubbles, settled UPI transfer cards, claimable Shagun gift envelopes, quick-pay attachment sheet, and smart `₹amount` instant transfer composer.
- **Pay & UPI:** Tappable RuPay `•• 4821` virtual card, Add funds, Scan UPI / To Bank / Shagun / Request sheets, interactive Savings Vaults (`Goa Trip`, `Emergency`), and live Recent Activity ledger.
- **Feed & Stories:** Interactive stories tray with fullscreen viewer and status updates, photo posts with likes, comments modal, Shagun tipping, bookmarks, and follow toggles.
- **Discover:** Local merchant perks (`Chai Point 5% back`, `Banjara Kitchen ₹100 off`) and Friends Moments linked straight to chats.
- **Multi-language & Theme:** Searchable picker with 10 popular + all 22 scheduled Indian languages (with automatic RTL support for Urdu, Arabic, Kashmiri, and Sindhi), plus Light (Warm Ivory & Peacock Teal) and Dark (Deep Pine & Teal Mint) themes.
- **100% Offline Assets:** Bundled Space Grotesk, Instrument Sans, and Space Mono TrueType fonts and local photography.

## Development
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

> **Note:** All UPI transfers, balances, cards, and vaults use local in-memory demo state (`VerveStore`). No real banking backend is connected.
