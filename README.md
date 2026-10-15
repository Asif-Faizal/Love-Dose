# Mission Cupid 🎮

A tiny Flutter mini-game that starts out silly and… doesn't end silly.

It plays like a goofy 3–5 minute arcade challenge — catch hearts, match emoji
cards, survive an unfair quiz, spin a prize wheel — and then quietly turns into
a heartfelt proposal. Fully offline: no backend, no logins, no permissions, no
analytics, no network calls.

> **Spoiler-free tip:** if you're the one being asked to play this, stop
> reading here. 🙂

## The flow

| # | Screen | What happens |
|---|--------|--------------|
| 0 | Home | "Mission Cupid 🎮" — playful, no romance imagery. **START MISSION**. |
| 1 | Catch the Hearts | Tap 12 falling hearts in 30 s. Golden hearts = +3. Socks, fish and onions are harmless distractions. Time up → friendly **TRY AGAIN**. |
| 2 | Memory Challenge | 6 emoji pairs (☕ 🍕 ⭐ 🐱 🍦 🎬) with 3D flips, move + pair counters. |
| 3 | The Completely Unfair Quiz | 4 questions where every answer is correct. Exaggerated reactions. |
| 4 | Bonus Round | Prize wheel (always lands on **MYSTERY REWARD 🎁**), a suspicious "loading" bar, **OPEN YOUR REWARD**. |
| 5 | Plot twist | Colour drains to a dark, quiet scene. Lines appear one at a time; waits for a tap. |
| 6 | The question | Beating heart, slow cinematic lines, then the question with **YES, ABSOLUTELY ❤️** and **I NEED A MOMENT 🥹**. |
| ✓ | Success | Confetti, celebratory chime, personalised message, **Play again**. |
| ⏸ | Need a moment | Warm, zero-pressure screen with no timers. **BACK TO THE QUESTION** and YES both stay available. |

## Personalise it

Everything personal lives in **one file**:
[`lib/config/proposal_config.dart`](lib/config/proposal_config.dart). Edit the
`missionConfig` constant at the bottom — no game logic needs to change.

```dart
const ProposalConfig missionConfig = ProposalConfig(
  herName: 'Sam',            // shown only in the finale ("Sam,\nWill you…")
  myName: 'Alex',            // signs the success screen ("— Alex")
  sharedMemories: [          // optional, shown one by one in the plot twist
    'That rainy afternoon at the bookshop.',
  ],
  photos: [                  // optional polaroids on the success screen
    'assets/images/us.jpg',
  ],
  accentColor: Color(0xFFE8A0BF),          // optional favourite colour
  secondaryAccentColor: Color(0xFFE9C46A), // optional second colour
  revealMusicAsset: 'sounds/our_song.mp3', // optional, loops quietly from the twist
  // Optional overrides (defaults shown in the class):
  // question, personalMessage, yesButtonLabel, momentButtonLabel,
  // successTitle, achievementText
);
```

Notes:

- Every optional field can stay `null` / empty — the game just skips it.
- **Photos:** drop files into `assets/images/` (already registered in
  `pubspec.yaml`) and reference them as `'assets/images/<file>'`. A missing or
  broken photo is hidden automatically.
- **Music:** drop an `.mp3`/`.wav`/`.ogg` into `assets/sounds/` and reference it
  *relative to `assets/`*, e.g. `'sounds/our_song.mp3'`. If it's missing, the
  game stays silent and carries on.
- Her name is deliberately never shown before the reveal so the surprise holds.
- The joke copy for the levels lives in the screens/models
  (`lib/models/quiz.dart`, `lib/models/heart_game.dart`, …) if you want to
  tweak the humour.

## Run it

Requirements: Flutter 3.38+ (developed and verified with Flutter **3.47.7** /
Dart **3.13.5**).

```bash
flutter pub get

# Fastest way to try it: Chrome
flutter run -d chrome

# Linux desktop (needs: clang cmake ninja-build pkg-config libgtk-3-dev,
# plus libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev for sound)
flutter run -d linux

# A connected phone / emulator
flutter devices
flutter run -d <device-id>
```

## Build it

```bash
# Android APK (install on her phone with: adb install <apk>)
flutter build apk --release
#   → build/app/outputs/flutter-apk/app-release.apk

# iOS (on macOS with Xcode + signing configured)
flutter build ios --release
#   or open ios/Runner.xcworkspace in Xcode and run on a device

# Web (static files you can host anywhere; bundles the CanvasKit renderer
# instead of loading it from Google's CDN)
flutter build web --release --no-web-resources-cdn
#   → build/web/   (serve with e.g. `python3 -m http.server -d build/web 8080`)

# Linux desktop
flutter build linux --release
#   → build/linux/x64/release/bundle/mission_cupid
```

## Check it

```bash
flutter analyze
flutter test
```

The tests cover the game logic (scoring, time-up, distractions, memory
matching/mismatch, quiz data, rigged wheel maths, name personalisation) and
widget flows for every screen: winning the heart game and the retry path,
solving the memory board, finishing the quiz, the reward sequence, the reveal
waiting for a tap, both proposal answers (including going back from "I need a
moment" and saying yes from there), personalisation, a complete home → success →
replay playthrough, and a small-phone (320×568) overflow check for every stage.

## Project layout

```
lib/
  main.dart                 entry point (enables sound + haptics)
  app.dart                  MaterialApp + MissionFlow (explicit stage machine)
  config/proposal_config.dart   ← personalise here
  models/                   pure game logic (heart game, memory, quiz, stages)
  screens/                  home, heart_game, memory_game, quiz, reward,
                            reveal, proposal, moment, success
  widgets/                  arcade/elegant buttons, backgrounds, particles,
                            confetti, animated heart, story lines, spin wheel
  services/feedback_service.dart  sounds + haptics (fail-safe, mutable)
  theme/app_theme.dart      palettes, fonts, reduced-motion helper
assets/
  fonts/                    Fredoka + Playfair Display (SIL OFL, licences included)
  sounds/                   synthesised effects (regenerate: python3 tool/generate_sounds.py)
  images/                   put optional photos here
test/                       unit + widget tests
```

## Design notes

- Three visual acts: bright arcade → dusky "something's off" → dark, warm,
  elegant finale with its own serif typography.
- Respects the OS **reduce motion** setting (ambient animations stop, transitions
  shorten, less confetti).
- Sound can be muted from the speaker icon on any level. Haptics on taps,
  matches and wins (mobile only).
- No route stack: progression is an explicit state machine, the system back
  gesture is disabled so the surprise can't be skipped by accident, and every
  screen has a way forward (no dead ends).
- Portrait-locked on phones; content is width-capped and scrollable so it fits
  small and large screens.

## Offline / privacy

No network requests, no data collection, no permissions in release builds.
(Flutter's debug/profile Android manifests include `INTERNET` only for hot
reload tooling — that's standard and not present in release.)

One caveat for the **web** build only: even with `--no-web-resources-cdn`,
Flutter web downloads its colour-emoji fallback font from
`fonts.gstatic.com` the first time emoji are rendered (without it, emoji show
as blank boxes when offline). On Android/iOS/desktop the system emoji font is
used and everything is local.
