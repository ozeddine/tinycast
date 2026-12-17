# Fork Maintenance Runbook (`ozeddine/tinycast`)

This fork keeps **macOS 15 (Sequoia)** support alive while tracking upstream
[`abue-ammar/tinycast`](https://github.com/abue-ammar/tinycast).

## Branch Model

| Branch | Purpose | Rules |
| --- | --- | --- |
| `main` | Pure mirror of `upstream/main` | **Never commit fork changes here.** Fast-forward only. |
| `sequoia` | **Default branch** on GitHub | Holds all macOS 15 compatibility changes. Never force-push. |
| `sync/vX.Y.Z` | Short-lived merge branch per sync | Merge upstream stable tag here, fix, verify, merge back into `sequoia`, then delete. |

Inspect the full fork diff at any time:

```sh
git diff main...sequoia --stat
```

## Syncing with Upstream (every 1–2 stable tags / ~2–4 weeks)

Sync against **upstream stable tags** rather than arbitrary mid-week `main` commits:

```sh
# 1. Fetch upstream commits and tags, fast-forward mirror `main`
git fetch upstream --tags
git switch main
git merge --ff-only upstream/main
git push origin main

# 2. Pick the latest stable tag (skip -beta / -alpha)
git tag --sort=-creatordate | grep -v -E 'beta|alpha|sequoia' | head -n 5

# 3. Create a short-lived sync branch from `sequoia` and merge the tag
git switch -c sync/v0.20.0 sequoia
git merge v0.20.0
```

Resolve any merge conflicts or newly added macOS 26+ APIs (gate new macOS 26 features behind
`#available(macOS 26.0, *)` — see [FORK.md](../FORK.md) for the backport policy), then verify:

```sh
./Scripts/verify-macos15.sh
```

Once verified and smoke-tested on macOS 15:

```sh
# 4. Merge back into `sequoia` (NEVER squash-merge — squashing loses the merge base!)
git switch sequoia
git merge --no-ff sync/v0.20.0   # or --ff-only if clean
git push origin sequoia
git branch -d sync/v0.20.0

# 5. Tag by name only (NEVER `git push --tags`, which would push upstream tags to your fork)
git tag -a v0.20.0-sequoia.1 -m "Tinycast 0.20.0 for macOS 15 (Sequoia)"
git push origin v0.20.0-sequoia.1
```

Also update the modification log in [FORK.md](../FORK.md) with the sync date and any new macOS 15
adjustments.

## Local Signed Build & Install

Create the `Tinycast Self-Signed` identity once per [docs/signing.md](signing.md) so macOS keeps
your Accessibility and Full Disk Access permissions across rebuilds.

Then build a signed Release DMG (keep `CFBundleShortVersionString` clean `X.Y.Z` without the
`-sequoia` suffix):

```sh
./Scripts/build-dmg.sh 0.20.0
```

Or build a side-by-side Debug app (`Tinycast Dev.app`, bundle ID `com.abueammar.tinycast.dev`) to
smoke-test a sync before replacing `/Applications/Tinycast.app`:

```sh
xcodebuild -project Tinycast.xcodeproj -scheme Tinycast -configuration Debug \
  -destination "platform=macOS,arch=arm64" build
```

## Notes

- **Workflows:** Leave upstream `.github/workflows/*` untouched to avoid merge conflicts; disable
  any unused upstream workflows in the GitHub Actions UI if desired.
- **`git rerere`:** Enabled locally (`git config rerere.enabled true`) to assist with trial merges.
- **In-app updater:** `ReleaseFeed.repository` points to `ozeddine/tinycast`, and `AppVersion`
  ignores `-sequoia.N` tags, so your Sequoia build will not prompt to overwrite itself with
  upstream macOS 26 builds.
