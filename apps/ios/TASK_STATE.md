# Gary iOS 18 port status

- Upstream base: `fd5b3430ad90ab5b6482011b0189f15d01d544a0` from `TheSolyboy/gary` `main`.
- Fork: `n0pashkov/gary`; branch: `ios18-compat`; remotes: `origin` and `upstream`.
- Current stage: port builds and launches on the iOS 18.5 simulator; fixing test and fake-server issues before the final CI run.

## Implemented

- iOS 18.0 deployment targets, availability-gated iOS 26 SwiftUI styling, and iOS 18 material fallbacks.
- SideStore connection sharing through a protected App Group file while the main app retains its Keychain entry; separate full and SideStore IPA profiles.
- ATS exception scoped to the NetBird overlay CIDR; HTTPS keeps standard certificate checks.
- iOS 18 workflow generates the project, resolves packages, runs simulator tests, captures screens, builds both arm64 device IPAs, verifies them, and uploads logs and artifacts.
- Replaced the memory screen's `WKWebView.callAsyncJavaScript` with `evaluateJavaScript`; the simulator previously failed to load `libswiftWebKit.dylib` on app launch.

## Latest CI run

- Run `47728818231`: https://github.com/n0pashkov/gary/actions/runs/47728818231
- XcodeGen, package resolution, simulator selection, screenshot capture, both IPA builds, package verification, and artifact upload succeeded.
- Simulator tests found two incorrect expectations: the existing-chat picker dismisses after model selection, and clearing the SideStore App Group copy must leave the app's Keychain source intact. Both tests are corrected locally.
- Screenshot and server logs found a fake-daemon bug: the memory graph client sends `limit=all`, but the route tried `int("all")`. The route and a graph-loading UI regression test are corrected locally.
- The run captured 35 screenshots and produced both IPAs. The memory screenshot shows the fake-daemon error above; the corrected run must replace it.
- The downloaded artifacts are in `dist/ios18/`. Both IPAs passed ZIP and local plist/Mach-O checks: iPhoneOS, arm64, minimum iOS 18.0, bundle IDs, and ATS range. macOS verification logs show valid ad-hoc signatures and the expected entitlements.

## Next actions

1. Commit and push the focused test/fake-server fixes.
2. Rerun CI and inspect unit/UI tests, the memory screenshot, and the fake-daemon log.
3. Replace `dist/ios18/` with the newest run's IPA, checksum, xcresult, logs, and screenshots; write `FINAL_REPORT.md`.

## Limits

- No physical iPhone, Apple signing account, live Gary Server, or real NetBird peer is available here. Device installation and live-server behavior remain unverified.
