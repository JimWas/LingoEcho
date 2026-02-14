# LingoEcho

LingoEcho is a premium, Apple‑native SwiftUI phrasebook that lets travelers record and replay essential phrases with phonetic guidance, offline packs, and optional monthly subscription support.

## Key Features
- Language selection (English, Korean, Japanese, Spanish)
- Phrase library with categories and phonetic guidance
- Per‑phrase recording (AVAudioRecorder) and playback (AVAudioPlayer)
- Text‑to‑speech for phrases (AVSpeechSynthesizer)
- Offline JSON phrase data (`Phrases.json`)
- Premium gating with StoreKit 2 (monthly subscription)
- Welcome/tutorial flow with tracking prompt (ATT)
- Modern “card” UI with haptics and micro‑interactions

## Project Structure
- `Lingo Echo/ContentView.swift`
  - Main UI, card layout, premium gating, progress indicator
- `Lingo Echo/LingoEchoViewModel.swift`
  - Audio recording, playback, metering, TTS, haptics
- `Lingo Echo/Phrase.swift`
  - Data model for languages, categories, phrases
- `Lingo Echo/Phrases.json`
  - Phrase content (offline data)
- `Lingo Echo/PremiumManager.swift`
  - StoreKit 2 purchase flow and entitlements
- `Lingo Echo/PaywallView.swift`
  - Premium paywall UI
- `Lingo Echo/WelcomeView.swift`
  - Intro/tutorial flow + ATT prompt on first launch
- `Lingo Echo/SettingsView.swift`
  - Settings (tutorial reset, permissions, premium status)

## Requirements
- Xcode 15+ recommended
- iOS 18.6+ deployment target (see project settings)
- StoreKit 2 enabled

## Setup
1. Open `Lingo Echo.xcodeproj` in Xcode.
2. Ensure `Phrases.json` is part of the app target resources (Xcode > Build Phases > Copy Bundle Resources).
3. Add these Info.plist keys (project uses generated Info.plist):
   - `NSMicrophoneUsageDescription`
   - `NSUserTrackingUsageDescription`
4. Run on device for microphone recording and ATT prompt testing.

## StoreKit Configuration (Local Testing)
1. Create a StoreKit config file in Xcode (`LingoEcho.storekit`).
2. Add an auto‑renewable subscription product:
   - Product ID: `com.lingoecho.premium.monthly`
   - Duration: 1 Month
   - Price: e.g. $4.99
3. Attach the StoreKit config to the Run scheme.

## Premium Entitlements
- Premium unlocks the phrase packs:
  - Travel, Medical, Transportation, Business
- Ads are disabled in premium builds (AdMob integration TBD).

## Adding New Phrases
Edit `Lingo Echo/Phrases.json` and ensure each phrase has:
- `id` (unique, stable)
- `english`
- `translations` (keys: `en`, `ko`, `ja`, `es` as needed)
- `phonetics` (same language keys as `translations`)
- `category`

## Audio Notes
- Recordings are stored in the Documents directory.
- Filenames follow: `<language_code>_<phrase_id>.m4a`
- Recording and playback use AVAudioSession (iOS only; macOS guarded).

## Privacy
- Microphone and Tracking usage descriptions are required for builds.
- Tracking permission is requested once on first launch (Welcome screen).

## Troubleshooting
- If the premium button is disabled, ensure StoreKit config is attached or App Store Connect product exists.
- If playback is silent, test on physical device and verify recording exists (Recorded indicator).

## Contributing
- Keep UI changes aligned with the “Apple‑native” design language.
- Prefer incremental updates to phrase content and categories.
- Update `CHANGELOG.md` for any user‑visible changes.
