# Tinycast — macOS 15 (Sequoia) Fork Notice

This repository (`ozeddine/tinycast`) is a modified fork of
[`abue-ammar/tinycast`](https://github.com/abue-ammar/tinycast), maintained to keep
**macOS 15 (Sequoia)** compatibility while tracking upstream bug fixes and features.

Per **AGPL-3.0 Section 5(a)**, this file records the modifications made to the upstream work and
the dates they were introduced.

## Modification Log

- **2026-12-17** — Initial macOS 15.0 (Sequoia) compatibility port based on upstream `main`
  (`a66b9601`, post-`v0.19.1`):
  - Lowered deployment target from `26.0` to `15.0` in `project.yml` and
    `Tinycast.xcodeproj/project.pbxproj` (built against the macOS 26 SDK with weak-linked macOS
    26 frameworks).
  - Added `#available(macOS 26.0, *)` Liquid Glass fallbacks (`NSVisualEffectView` in
    `Tinycast/DesignSystem/GlassEffectView.swift`, `.ultraThinMaterial` via `.compatibleGlass(...)`
    and `CompatibleGlassContainer` in `Tinycast/DesignSystem/Theme.swift`) across 15 UI views.
  - Gated `FoundationModels` (Apple Intelligence) behind `#available(macOS 26.0, *)` in
    `AIProviderFactory.swift` and `AppleIntelligenceProvider.swift`.
  - Ported loopback TCP listeners in `OpenCodeMCPBridge.swift` and `MCPOAuthListener.swift` from
    macOS 26 `NetworkListener`/`NetworkConnection` to `NWListener`/`NWConnection`.
  - Replaced macOS 26 `NotificationCenter.ObservationToken` with `NotificationToken` in
    `RegionNumberFormatMonitor.swift`, `NoteEditorView.swift`, and `WindowSwitchSession.swift`.
  - Added macOS 15 fallbacks for `posix_spawn_file_actions_addchdir_np` (`PseudoTerminal.swift`),
    `AVURLAsset.audiovisualTypes()` (`QuickLookPolicy.swift`), `MKMapItem.placemark`
    (`WeatherCitySearch.swift`), `dropDestination` (`OnboardingSetupPages.swift`),
    `TranslationSession` (`TextTranslator.swift`), and `ForEach(Array(...enumerated()))`
    (`BackupSettingsView.swift`, `WeatherSettings.swift`).
  - Added Xcode 26.3 / Swift 6.2 compatibility fixes in `OverflowFade.swift`, `CalcEngine.swift`,
    `HyperKeyEngine.swift`, `ProcessLink.swift`, `CalendarSettingsView.swift`, and
    `OnboardingSetupPages.swift`.
  - Fixed `PrivacySettings.init(version:)` in `Permissions.swift` (`case (...26, _):`) so macOS 15
    labels Accessibility correctly and opens the Full Disk Access pane instead of falling through to
    the macOS 27.3+ branch.
  - Retargeted in-app release feed in `ReleaseFeed.swift` from `abue-ammar/tinycast` to
    `ozeddine/tinycast`.
  - Updated `README.md` and added `FORK.md`, `Scripts/verify-macos15.sh`, and
    `docs/fork-maintenance.md`.

## Backport Policy

- **Gate, don't reimplement:** When upstream introduces a feature relying on a macOS 26+ framework
  (such as `FoundationModels` or headless `TranslationSession`), gate it behind
  `#available(macOS 26.0, *)` with a clean fallback or disabled state on macOS 15. Do not build
  parallel fork-only features.
- **Minimal upstream diff:** Keep macOS 15 helpers centralized in existing design-system files
  (`Theme.swift`, `GlassEffectView.swift`) and avoid modifying `.github/workflows/` or adding new
  `.swift` files to `project.pbxproj`.
- **Exit criterion:** If upstream adopts a macOS 26+ API that is foundational to the core launcher
  with no clean fallback (or when macOS 15 is no longer needed), freeze `sequoia` at the last
  working tag and cherry-pick critical fixes only.

## License

This fork remains licensed under the **GNU Affero General Public License v3.0 (AGPL-3.0)** — see
[LICENSE](LICENSE). Upstream copyright belongs to Abue Ammar and Tinycast contributors.
