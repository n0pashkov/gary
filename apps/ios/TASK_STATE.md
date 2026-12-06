# Gary iOS 18 port status

- Upstream base: `fd5b3430ad90ab5b6482011b0189f15d01d544a0` from `TheSolyboy/gary` `main`.
- Fork: `n0pashkov/gary`; branch: `ios18-compat`; remotes: `origin` and `upstream`.
- Source work: iOS 18.0 deployment targets; iOS 26 SwiftUI APIs are availability-gated; SideStore connection sharing uses the protected App Group file while the app retains its Keychain entry; APNs stays enabled only in the full profile.
- CI and packaging: added the iOS 18 simulator, UI/unit test, screenshot, arm64 IPA, entitlements and archive validation workflow.

## Verification

- Passed: `actionlint`, Bash syntax checks, Python bytecode compilation, project YAML parsing, `git diff --check`, and a local fake-server health request.
- Xcode build and simulator tests have not run locally because this host is Linux and has no Xcode or Swift toolchain.
- GitHub Actions run: not started yet. Record its run ID and diagnostics here after push.

## Pending

- Push this work to the fork and inspect the macOS CI results. Fix build or test failures and rerun as needed.
- Download and verify the SideStore IPA, checksums, test/build logs, screenshots and xcresult into `dist/ios18/`.
- Write `FINAL_REPORT.md` after the CI result is known.

## Limits

- No physical iPhone, Apple signing account, NetBird network or live Gary Server is available in this session. Device installation and live-server behavior remain unverified.
