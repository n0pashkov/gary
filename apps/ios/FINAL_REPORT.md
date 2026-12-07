# Gary iOS 18 port report

Fork: https://github.com/n0pashkov/gary/tree/ios18-compat  
Upstream base: `fd5b3430ad90ab5b6482011b0189f15d01d544a0`  
Verified app commit: `2da19d9866addfb2f35b4b219948149e7bb39a7d`

The native app targets iOS 18.0. iOS 26 glass effects have iOS 18 material fallbacks; GaryKit, memory, attachments, assets and the Share Extension remain included. The SideStore profile uses an App Group to share the connection with the extension and omits APNs. The full profile retains Keychain Sharing and APNs entitlements. See [IOS18_COMPATIBILITY.md](IOS18_COMPATIBILITY.md) for details and [README-IOS18.md](README-IOS18.md) for installation, builds and upstream synchronization.

## Verification

[Run 47815416583](https://github.com/n0pashkov/gary/actions/runs/47815416583) (attempt 2, commit `1740c48`) passed the full workflow: iOS 18.5 and iOS 26 each passed 154 Swift tests and all 11 UI tests, including the model and reasoning picker; screenshots and both device packages also passed.

[Run 47784599977](https://github.com/n0pashkov/gary/actions/runs/47784599977) built with Xcode 26 and passed 154 Swift tests, 11 UI tests on iOS 18.5, 35 screenshots and validation of both arm64 iPhoneOS packages. The downloaded IPAs passed local checksum and ZIP integrity checks. Its overall status is failure because the additional iOS 26 step timed out before XCTest started. Earlier run `47778517184` reached iOS 26 tests and reported three UI failures; the subsequent picker and keyboard changes have not been verified on iOS 26. Follow-up run `47799828172` was cancelled while queued, before a runner started. The workflow mitigation in `8837c58` therefore remains unverified.

The local `dist/ios18/` directory contains the IPAs, checksums, screenshots, build and test logs, and result bundles. The [CI artifact](https://github.com/n0pashkov/gary/actions/runs/47784599977/artifacts/16048062428) is retained by GitHub for 30 days.

| Package | SHA-256 |
|---|---|
| `Gary-iOS18-SideStore.ipa` | `a781cbecf488aeca6114945ddabdc7eaba816ddb54d489cbc13778a953212543` |
| `Gary-iOS18.ipa` | `26af8a7b981c7880e74987561554c75a47752d30757484d296e9001097bd40e6` |

Both packages are ad-hoc signed with no provisioning profile and require re-signing. SideStore must register the app and extension identifiers and provision their App Group. The user reports installing and successfully using the app on a physical iPhone through LiveContainer. The exact scenarios exercised were not independently recorded; direct SideStore installation, the Share Sheet, camera, microphone, live Gary Server and real NetBird connection were not independently verified. APNs is unavailable in the SideStore profile. Run `47806343199` subsequently passed all 154 Swift tests and 10 of 11 UI tests on iOS 26; the remaining picker test failed to find the effort row after scrolling. Commit `1740c48` adjusts the test, and its repeat run is awaiting a runner. The subsequent successful run verified the picker and keyboard scenarios on iOS 26.
