<h1 align="center">
  <a href="https://github.com/ozeddine/tinycast"><img src="docs/images/icon.png" alt="Tinycast app icon" width="128" height="128"></a><br>
  Tinycast (macOS 15 Sequoia Fork)
</h1>

<p align="center">
  A macOS 15+ maintained fork of <a href="https://github.com/abue-ammar/tinycast">abue-ammar/tinycast</a> — tracking upstream fixes and features for macOS 15 (Sequoia) and newer.
</p>

<p align="center">
  <a href="#install"><strong>Install</strong></a> ·
  <a href="#build"><strong>Build</strong></a> ·
  <a href="#macos-15-compatibility"><strong>macOS 15 Notes</strong></a> ·
  <a href="FORK.md"><strong>Fork Policy</strong></a> ·
  <a href="https://github.com/abue-ammar/tinycast"><strong>Upstream</strong></a>
</p>

<p align="center">
  <a href="https://github.com/ozeddine/tinycast/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/github/release/ozeddine/tinycast.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;label=RELEASE&amp;logo=lu:Tag&amp;valueColor=60A5FA" /><img alt="Latest release" src="https://shieldcn.dev/github/release/ozeddine/tinycast.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;label=RELEASE&amp;logo=lu:Tag&amp;valueColor=2563EB" /></picture></a>
  <a href="https://github.com/ozeddine/tinycast/releases"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/github/downloads/ozeddine/tinycast.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;label=DOWNLOADS&amp;logo=lu:CloudDownload&amp;valueColor=A78BFA" /><img alt="Total downloads" src="https://shieldcn.dev/github/downloads/ozeddine/tinycast.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;label=DOWNLOADS&amp;logo=lu:CloudDownload&amp;valueColor=7C3AED" /></picture></a>
  <br>
  <picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/MACOS-15%2B.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=apple" /><img alt="macOS 15 or later" src="https://shieldcn.dev/badge/MACOS-15%2B.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=apple" /></picture>
  <picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/SWIFT-6.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=swift&amp;valueColor=FB923C" /><img alt="Swift 6" src="https://shieldcn.dev/badge/SWIFT-6.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=swift&amp;valueColor=EA580C" /></picture>
  <a href="LICENSE"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/LICENSE-AGPL--3.0.svg?variant=ghost&amp;font=geist-mono&amp;mode=dark&amp;logo=lu:Scale" /><img alt="License: AGPL-3.0" src="https://shieldcn.dev/badge/LICENSE-AGPL--3.0.svg?variant=ghost&amp;font=geist-mono&amp;mode=light&amp;logo=lu:Scale" /></picture></a>
</p>

<p align="center">
  <img src="docs/screenshot.jpg" alt="Tinycast command palette">
</p>

Built with SwiftUI and AppKit. No dependencies, no Electron, no telemetry. It runs your Raycast
extensions, too.

Upstream [Tinycast](https://github.com/abue-ammar/tinycast) requires macOS 26 or later (its last
official Sequoia release was `v0.9.7-sequoia`). This fork lowers the deployment target to **macOS
15.0 (Sequoia)** and periodically merges upstream bug fixes and features.

## macOS 15 Compatibility

Everything in Tinycast builds against the macOS 26 SDK with a `15.0` deployment target so macOS
26-only symbols are weak-linked:

- **Liquid Glass → Native Vibrancy:** On macOS 15, `NSGlassEffectView` and `.glassEffect(...)` fall
  back to native `NSVisualEffectView` (`.hudWindow`) and `.ultraThinMaterial`. On macOS 26+, Liquid
  Glass is used as normal.
- **Apple Intelligence (`FoundationModels`) & On-Device Translation:** Both require macOS 26+ and are
  gracefully disabled/guarded on macOS 15. All other AI providers (OpenAI, Anthropic, Gemini,
  Ollama, Codex, Claude, etc.) and on-device CoreML Dictation work on macOS 15.
- **In-app Updates:** Pointed at `ozeddine/tinycast` so your Sequoia build will not be overwritten
  by upstream macOS 26 releases.

## Install

Download the latest Apple silicon (`arm64`) DMG from
[Releases](https://github.com/ozeddine/tinycast/releases/latest) and drag `Tinycast.app` to
`/Applications`.

Because release builds are self-signed (not notarized with an Apple Developer ID), clear the
quarantine attribute once after downloading:

```sh
xattr -dr com.apple.quarantine "/Applications/Tinycast.app"
```

## Build

Requires **macOS 15.0 or later** and **Xcode 26** (Swift 6.2).

```sh
git clone https://github.com/ozeddine/tinycast.git
cd tinycast
./Scripts/verify-macos15.sh
```

For a stable local self-signed identity (so macOS keeps Accessibility and Full Disk Access grants
across rebuilds), see [docs/signing.md](docs/signing.md).

## Syncing with Upstream

`main` is kept as an untouched fast-forward mirror of `upstream/main`; all macOS 15 compatibility
work lives on `sequoia` (the default branch). See [docs/fork-maintenance.md](docs/fork-maintenance.md)
for the full sync, verification, and tagging runbook, and [FORK.md](FORK.md) for the AGPL §5
modification log and backport policy.

## License

Tinycast is licensed under the [AGPL-3.0 license](LICENSE). Upstream project by
[Abue Ammar](https://github.com/abue-ammar/tinycast). See [FORK.md](FORK.md) for modifications.
