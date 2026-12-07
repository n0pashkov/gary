# Gary iOS 18 port status

- Upstream base: `fd5b3430ad90ab5b6482011b0189f15d01d544a0` from `TheSolyboy/gary` `main`.
- Fork: `n0pashkov/gary`; branch: `ios18-compat`; remotes: `origin` and `upstream`.
- Current stage: iOS 18.5 port and packages are verified; completed iOS 18 and iOS 26 simulator verification.

## Implemented

- iOS 18.0 deployment targets, availability-gated iOS 26 SwiftUI styling, and iOS 18 material fallbacks.
- SideStore connection sharing through a protected App Group file while the main app retains its Keychain entry; separate full and SideStore IPA profiles.
- ATS exception scoped to the NetBird overlay CIDR; HTTPS keeps standard certificate checks.
- iOS 18 workflow generates the project, resolves packages, runs simulator tests, captures screens, builds both arm64 device IPAs, verifies them, and uploads logs and artifacts.
- Follow-up CI startup mitigation in commit `8837c58`: shut down the iOS 18 simulator, wait for the iOS 26 simulator to boot, and disable parallel test execution on iOS 26.
- Replaced the memory screen's `WKWebView.callAsyncJavaScript` with `evaluateJavaScript`; the simulator previously failed to load `libswiftWebKit.dylib` on app launch.

## Latest CI run

- Run `47815416583` attempt 2: https://github.com/n0pashkov/gary/actions/runs/47815416583 — success on commit `1740c48`. iOS 18.5 and iOS 26 each passed 154 Swift tests and all 11 UI tests; screenshots, both IPA builds and artifact upload passed.

- Run `47806343199`: iOS 18 passed; iOS 26 passed 154 Swift tests and 10 of 11 UI tests. The remaining test did not scroll far enough to find `effort-high`. Commit `1740c48` adds bounded scrolling. Run `47815416583` was cancelled after 15 minutes in the GitHub queue without an assigned runner; a rerun is pending.

- Run `47806343199`: https://github.com/n0pashkov/gary/actions/runs/47806343199
- Manually dispatched to retry iOS 26 verification; currently queued with no macOS runner assigned.

- Run `47784599977`: https://github.com/n0pashkov/gary/actions/runs/47784599977
- Tested commit `2da19d9866addfb2f35b4b219948149e7bb39a7d`. Required iOS 18.5 checks passed: 154 Swift tests in 29 suites, all 11 UI tests, all 35 screenshots, and package verification for both arm64 iPhone IPAs. Both downloaded IPAs passed local SHA-256 and ZIP integrity checks.
- The overall job failed because the optional iOS 26 step timed out after 30 minutes while Xcode prepared/signed the UI test runner. No iOS 26 XCTest case started. Logs and partial results are in `dist/ios18/`.
- Local artifact directory: `/home/justnik/Projects/gary-ios18/dist/ios18/`.

- Follow-up run `47799828172`: https://github.com/n0pashkov/gary/actions/runs/47799828172
- Commit `8837c582fe92338e95d0836747d62302fe674bf0`; the job was cancelled while queued and no runner started. The simulator startup mitigation remains unverified.

- Run `47778517184`: https://github.com/n0pashkov/gary/actions/runs/47778517184
- iOS 18.5 passed 154 unit tests and all 11 UI tests; all 35 screenshots completed; both arm64 iPhone IPAs passed package verification. The iOS 26 suite ran and failed three UI tests: the model row was not materialized in the picker, and the keyboard remained visible in the page/back and picker-sheet checks. The standalone sidebar keyboard check and all three artifact/Quiff tests passed. Current work adds picker scrolling, gives keyboard dismissal a responder-chain fallback when window editing does not end, and allows five seconds for simulator keyboard transitions.
- The run artifact is at `/tmp/gary-ios18-run-47778517184/gary-ios18-14/`.

- Run `47775206118`: https://github.com/n0pashkov/gary/actions/runs/47775206118
- iOS 18.5 passed the unit suite, screenshots, and both arm64 IPA package checks, but one page/back keyboard assertion failed on the sidebar opening. The optional iOS 26 step was skipped because the iOS 18 UI suite did not pass.
- The run artifact is at `/tmp/gary-ios18-run-47775206118/gary-ios18-13/`.

- Run `47769174329`: https://github.com/n0pashkov/gary/actions/runs/47769174329
- The iOS 18.5 suite passed (154 unit tests and 11 UI tests), all 35 screenshots completed, and both arm64 IPAs passed package verification. The optional iOS 26 step hit its 20-minute timeout before XCTest started: its partial log ends during build, the result bundle is empty, and the fake daemon received no app requests from that step. The iOS 26 step timeout is now 30 minutes for the next run.
- The run artifact is at `/tmp/gary-ios18-run-47769174329/gary-ios18-12/`.

- Run `47761378068`: https://github.com/n0pashkov/gary/actions/runs/47761378068
- All iOS 18 unit and UI tests passed (154 unit tests and 11 UI tests); 35 screenshots completed; both arm64 IPA builds and package verification passed. The optional iOS 26 suite had three failures: the model picker and keyboard picker could not find the `choice-chip` toolbar item, and the page/back keyboard test found the keyboard still visible after opening Settings. The selector already searched all accessibility element types, so the picker issue is now tracked as a toolbar layout problem.
- The run artifact is at `/tmp/gary-ios18-run-47761378068/`. It includes both IPAs, iOS 18 and iOS 26 xcresult bundles, screenshots, fake daemon log, and build/test logs.

- Run `47756574789`: https://github.com/n0pashkov/gary/actions/runs/47756574789
- All iOS 18 unit and UI tests passed (154 unit tests and 11 UI tests); 35 screenshots completed; both arm64 IPA builds and package verification passed. The optional iOS 26 suite reported two picker lookup failures because it exposed `choice-chip` with a different accessibility type. The selectors now locate the identifier across all accessibility element types.
- The run artifact is at `/tmp/gary-ios18-run-47756574789/`. It includes both IPAs, iOS 18 and iOS 26 xcresult bundles, screenshots, fake daemon log, and build/test logs.

- Run `47752696261`: https://github.com/n0pashkov/gary/actions/runs/47752696261
- All 154 unit tests and five compatibility smoke tests passed. Picker-sheet and standalone sidebar keyboard tests passed. The page/back test failed on the fourth composer/sidebar cycle after Skills because the keyboard still had a visible frame. Screenshots completed in 5m43s, both arm64 IPA builds and verification succeeded, and artifacts uploaded; iOS 26 was skipped because the iOS 18 UI suite failed.
- The run artifact is at `/tmp/gary-ios18-run-47752696261/gary-ios18-9/`. The latest fix makes `dismissKeyboard()` force editing to end in the active scene's key window, falling back to the responder-chain action when no foreground window exists.

- Run `47749436165`: https://github.com/n0pashkov/gary/actions/runs/47749436165
- The 154 unit tests and all five compatibility smoke tests passed. The picker-sheet and standalone sidebar keyboard tests passed; the page/back keyboard test failed after returning from Jobs. Screenshots completed in 4m37s, both arm64 IPA builds and verification succeeded, and artifacts uploaded. iOS 26 was skipped because the UI suite failed.
- The run artifact is at `/tmp/gary-ios18-run-47749436165/gary-ios18-8/`. `waitForNoKeyboard` now checks that the keyboard is absent or has zero height, matching the test's existing visible-keyboard check.

- Run `47743696986` attempt 2: https://github.com/n0pashkov/gary/actions/runs/47743696986
- The 154 unit tests passed and both arm64 IPA builds plus artifact upload succeeded. Three UI tests failed: the picker test skipped reopening the picker after changing models; the Home navigation and picker-sheet tests found the keyboard still visible. Screenshot capture hit its 5-minute timeout, so the iOS 26 step was skipped.
- The run artifact is at `/tmp/gary-ios18-run-47743696986/gary-ios18-7/`. The current fix removes `ComposerField`'s repeated programmatic focus request (no caller focuses it programmatically), restores the picker tap in the UI test, and gives screenshot capture 8 minutes.

- Run `47739811252`: https://github.com/n0pashkov/gary/actions/runs/47739811252
- XcodeGen, package resolution, 154 unit tests, screenshots, both arm64 IPA builds, and artifact upload succeeded. The iOS 18 UI suite had two failures: picker effort was queried in a new-chat sheet before its lower section was materialized, and the keyboard navigation test tapped Home before waiting for the sidebar to hide the keyboard. The iOS 26 step was skipped.
- The run artifact is at `/tmp/gary-ios18-run-47739811252/gary-ios18-6/`. Screenshot capture and both ad-hoc IPA packages were produced.
- Run `47737738884`: https://github.com/n0pashkov/gary/actions/runs/47737738884
- XcodeGen, package resolution, iOS 18 build, screenshots, both arm64 IPA builds, and artifact upload succeeded. The iOS 18 suite passed all 154 unit tests and 10 of 11 UI tests; the model picker test incorrectly tried to reopen a picker that remains open for a new chat. The iOS 26 step was skipped because of that test failure.
- The fake-daemon restart before screenshots succeeded. The downloaded run artifact will be used to inspect the UI failure and verify the approval screenshot and packages.
- Run `47732139877`: https://github.com/n0pashkov/gary/actions/runs/47732139877
- XcodeGen, package resolution, iOS 18.5 simulator tests (154 tests across 29 suites), 35 screenshots, both arm64 IPA builds, package verification, and artifact upload succeeded.
- The fixed graph fixture produced 90 memories and 245 edges in the memory screenshot.
- The optional iOS 26 run failed three UI tests: one reused an approval event already consumed during iOS 18 tests, and two launched from Home while expecting chat controls. Current changes restart the fake daemon before screenshots and iOS 26 tests, and open the `s-tools` fixture explicitly in picker tests.
- The reusable daemon restart script passed a local two-restart smoke check; workflow lint, Python parsing, shell syntax, and `git diff --check` passed.
- The downloaded artifacts for run `47732139877` are at `/tmp/gary-ios18-run-47732139877/gary-ios18-4/`.

## Next actions

1. Prepare an upstream issue and PR if requested.
2. Verify direct SideStore installation and individual physical-device scenarios when available.

## Limits

- The user reports successful installation and use on a physical iPhone through LiveContainer. Direct SideStore installation and individual device scenarios have not been independently verified here.
