# CLAUDE.md — Prezzy

Secret-Santa / gift-draw app. Plan a draw, assign participants, and share secret reveal
links; each person opens a web page to reveal who they drew. SwiftUI + Core Data on device,
with an optional Supabase backend for the secret links + a static reveal web page, and
RevenueCat for Pro.

## Project layout

```
Prezzy/
  PrezzyApp.swift              # @main
  EventsListView / EventEditView / EventDetailView   # events (draws)
  ParticipantEditView, DrawPlanner.swift, DrawValidation.swift, RevealView.swift
  PaywallView.swift, EntitlementStore.swift          # RevenueCat Pro
  SupabaseService.swift, AppConfig.swift             # backend config (keys pasted in AppConfig)
  NotificationScheduler.swift
  PersistenceController.swift, Prezzy.xcdatamodeld    # Core Data
supabase/   # migrations/ + edge functions (create_draw, reveal)
web/        # static reveal page (index.html)
PrezzyTests/, PrezzyUITests/
fastlane/   # metadata-only
```

## Build & run

Open `Prezzy.xcodeproj`. Scheme `Prezzy`. Bundle ID `com.whizbang.app.Prezzy`,
team `GEKZN86RYS`. The app builds and runs **offline**; the backend is optional.

```bash
xcodebuild -project Prezzy.xcodeproj -scheme Prezzy \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -configuration Debug build
```

## Architecture & backend

- **SwiftUI** views + **Core Data** (`PersistenceController`, `.xcdatamodeld`) for local state.
- **Supabase** (`SupabaseService`) provides the secret-link backend: `groups` + `reveals`
  tables (RLS-locked) and `create_draw` / `reveal` edge functions. `AppConfig.isBackendConfigured`
  flips true once `supabaseURL` / `supabaseAnonKey` are set. See `SETUP.md`.
- **RevenueCat** (`EntitlementStore`, `PaywallView`) gates Pro (e.g. participant cap).
- Reveal web page lives in `web/` (deployed to the reveal domain).

## Release (Xcode Cloud + Fastlane, metadata-only)

Builds/tests/TestFlight on **Xcode Cloud**. **Fastlane is metadata-only** (App Store text in
`fastlane/metadata/en-AU/`). GitHub Actions validate metadata on PRs / deploy on push to
`release`. `ci_scripts` submodule posts Discord build notifications. See the `ios-release`
skill. `fastlane/api_key.json` (gitignored) → `~/Development/keys/AuthKey_89962V788Y.p8`.
