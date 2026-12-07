# iOS 18 compatibility

The compatibility floor is iOS 18.0. The iOS 18 CI run uses Xcode 26 and iOS 18.5 Simulator. API availability is checked by the Xcode compiler and simulator tests in `.github/workflows/ios18.yml`.

| Area | Upstream behavior | iOS 18 implementation | Status |
|---|---|---|---|
| XcodeGen and Swift Package Manager | iOS 26.0 minimum | iOS 18.0 in both deployment settings | Implemented, awaiting Xcode 26 build |
| Gary's frosted controls | SwiftUI `glassEffect`, introduced in iOS 26 | Rounded regular material, the existing orange tint and hairline border | Implemented in `Gary/App/Theme.swift` |
| Chat navigation edge | `scrollEdgeEffectStyle`, introduced in iOS 26 | Visible regular material navigation background | Implemented in `Gary/Screens/ChatView.swift` |
| Scroll position and geometry | Scroll tracking used to keep the newest message in view | `defaultScrollAnchor` is available from iOS 18. Existing geometry and phase handlers are exercised by the iOS 18 build | Awaiting Xcode verification |
| Photos, files and camera | PhotosUI picker, file importer, UIKit and AVFoundation capture | Existing native implementations use APIs introduced before iOS 18 | Source audit complete, awaiting Xcode verification |
| Speech permission | `AVAudioApplication.requestRecordPermission` | API is available from iOS 17 and retains push-to-talk input | Source audit complete, awaiting Xcode verification |
| Artifacts and memory | `WKWebView` for trusted Gary server artifacts and the 3D memory stage | Existing WKWebView implementation | UI test and screenshot checks are in CI |
| Pairing and server traffic | Bearer token over the existing URLSession client | ATS permits insecure HTTP only for the NetBird `100.64.0.0/10` overlay CIDR. No global local-network exemption is set. HTTPS keeps normal certificate checks | Overlay HTTP pairing is covered by a simulator test |
| Share Extension | Main app and extension share the Gary connection through Keychain Sharing | The SideStore profile keeps the app Keychain entry and writes a protected App Group copy for the Share Extension. The extension remains included | Package validation and simulator test are in CI |
| Push Notifications | APNs device registration and notifications | Retained in the full profile. Omitted from the free-account SideStore profile because APNs provisioning is unavailable there | Expected SideStore limitation |
| Quiff, fonts and other assets | Original sprite sheet, bundled fonts, HTML and asset catalog | Copied into both device packages and verified before export | Package validation is in CI |

## Sideload signing profiles

`Gary-iOS18.ipa` is an ad-hoc signed, arm64 iPhone build with the original extension, Keychain Sharing and APNs entitlements. It has no provisioning profile or certificate. A developer team must provision the bundle identifiers and capabilities before using this package with a different signing service.

`Gary-iOS18-SideStore.ipa` is also an ad-hoc signed, arm64 iPhone build. SideStore re-signs it for the user's Apple Account. The Share Extension is included. The app keeps the connection in its Keychain and mirrors it to a protected App Group file for the extension. This profile does not request Keychain Sharing. APNs is omitted, so push notifications are unavailable.

The repository uses placeholder bundle identifiers. SideStore must be able to register them with the Apple Account. If an identifier is already registered, select a unique identifier in SideStore and keep the `.share` extension suffix.

SideStore documents a three-app limit and a limit of ten App IDs in a seven-day period for free Apple Accounts. The extension may need its own App ID. Confirm current account limits in SideStore before installing additional apps. SideStore requires LocalDevVPN for installation and refresh. Switch back to NetBird when connecting to Gary. If your iPhone cannot activate both VPN profiles, switch to LocalDevVPN only for SideStore, then restore NetBird. See the [SideStore installation prerequisites](https://docs.sidestore.io/docs/installation/prerequisites) and [account limits](https://docs.sidestore.io/docs/faq).

## API availability sources

- Apple documents `glassEffect` and `scrollEdgeEffectStyle` as iOS 26 APIs in [SwiftUI](https://developer.apple.com/documentation/swiftui/view/glasseffect%28_%3Ain%3A%29) and [scroll edge effects](https://developer.apple.com/documentation/swiftui/view/scrolledgeeffectstyle%28_%3Afor%3A%29).
- Apple documents the [iOS 18 scroll anchor](https://developer.apple.com/documentation/swiftui/view/defaultscrollanchor%28_%3Afor%3A%29).
- PhotosUI picker APIs used here are available before iOS 18, as described in [PhotosUI](https://developer.apple.com/documentation/photosui/photospicker).
- The current `AVAudioApplication` permission API is available from iOS 17, as described in [AVAudioApplication](https://developer.apple.com/documentation/avfaudio/avaudioapplication/requestrecordpermission%28completionhandler%3A%29).
- Apple documents the ATS exception format in [NSExceptionDomains](https://developer.apple.com/documentation/bundleresources/information-property-list/nsapptransportsecurity/nsexceptiondomains). The app only adds the NetBird overlay CIDR and keeps normal TLS validation.
- The app does not set [NSAllowsLocalNetworking](https://developer.apple.com/documentation/bundleresources/information-property-list/nsapptransportsecurity/nsallowslocalnetworking), which would also permit ATS access to other IP addresses.
