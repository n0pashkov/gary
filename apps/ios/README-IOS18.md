# Gary for iOS 18

This fork builds Gary as a native iOS 18 app with Xcode 26. It keeps the SwiftUI screens, GaryKit client, memory stage, attachments and Share Extension. On iOS 18, the frosted controls use regular material. On iOS 26, Gary retains Liquid Glass.

## Build and download

Open the fork's Actions page and run **iOS 18 compatibility** on `ios18-compat`. The workflow tests an iOS 18.5 iPhone simulator, runs the existing unit and UI suites against `apps/ios/ci/fake_daemon.py`, captures the screen set and then builds two Release arm64 device packages. It tests iOS 26 as well when that runtime is available.

Download the `gary-ios18-<run>` artifact. It contains both IPAs, SHA-256 checksums, xcresult bundles, build logs and screenshots.

- Use `Gary-iOS18-SideStore.ipa` for SideStore and a free Apple Account.
- `Gary-iOS18.ipa` keeps the standard cross-target Keychain and APNs entitlements for a developer team that provisions those capabilities.

Both packages are ad-hoc signed without a certificate or provisioning profile. SideStore must re-sign its package with your Apple Account. Verify downloaded checksums with `shasum -a 256 -c SHA256SUMS`.

## Install with SideStore

1. Install SideStore using its documented setup. Turn on LocalDevVPN when installing, updating or refreshing SideStore apps.
2. Import `Gary-iOS18-SideStore.ipa` into SideStore and let it re-sign the package.
3. Connect the iPhone to your NetBird network after SideStore setup. When SideStore needs a refresh, enable LocalDevVPN and return to NetBird afterward. If the two VPNs cannot be active together on your iPhone, switch profiles as needed.
4. Open Gary, enter your Gary Server address and bearer token, or scan the pairing QR code from Gary desktop Settings.
5. For HTTP, use the server's NetBird overlay address in `100.64.0.0/10`. Gary adds an ATS exception only for that CIDR. HTTPS uses standard iOS certificate checks. Self-signed or otherwise invalid certificates are rejected.

Free-account signing has Apple-imposed app and App ID limits. The SideStore build includes the Share Extension but does not receive APNs pushes. See [IOS18_COMPATIBILITY.md](IOS18_COMPATIBILITY.md) for the profile details.

## Build locally on macOS

Install Xcode 26 and XcodeGen 2.43.0. From the repository root, start the fake Gary server before running `xcodebuild test`:

```sh
sudo ifconfig lo0 alias 100.64.0.2 255.255.255.255
python3 apps/ios/ci/fake_daemon.py --host 100.64.0.2 --port 7517 &
```

Then generate the project, resolve packages and run the test suites:

```sh
cd apps/ios
xcodegen generate
xcodebuild -resolvePackageDependencies -project Gary.xcodeproj -scheme Gary
xcodebuild test -project Gary.xcodeproj -scheme Gary \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=18.5'
```

From the repository root, run `apps/ios/ci/screenshots.sh` with an available iOS 18 simulator identifier and the built app path to regenerate screenshots. To build and validate both device IPAs, run `apps/ios/ci/build-sidestore-ipa.sh DERIVED_DATA OUTPUT_DIRECTORY` from the repository root.

## Sync with upstream

The working branch is `ios18-compat`, based on upstream commit `fd5b3430ad90ab5b6482011b0189f15d01d544a0`. To update it without rewriting its history:

```sh
git fetch upstream
git switch ios18-compat
git merge upstream/main
```

Resolve conflicts in iOS sources, regenerate the Xcode project, rerun the `ios18.yml` workflow and update [IOS18_COMPATIBILITY.md](IOS18_COMPATIBILITY.md) for changed APIs. The original upstream `ios.yml` remains available for the iOS 26 simulator workflow.
