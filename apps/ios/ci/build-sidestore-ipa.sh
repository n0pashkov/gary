#!/bin/bash
# Build and validate two re-signable iPhone IPAs. No signing account is used.
set -euo pipefail

DERIVED_DATA=${1:?usage: build-sidestore-ipa.sh DERIVED_DATA OUTPUT_DIR}
OUTPUT_DIR=${2:?usage: build-sidestore-ipa.sh DERIVED_DATA OUTPUT_DIR}
mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR=$(cd "$OUTPUT_DIR" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

xcodebuild -project apps/ios/Gary.xcodeproj -scheme Gary -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath "$DERIVED_DATA" \
  ARCHS=arm64 CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO build \
  2>&1 | tee "$OUTPUT_DIR/device-build.log"
APP="$DERIVED_DATA/Build/Products/Release-iphoneos/Gary.app"
test -d "$APP/PlugIns/GaryShare.appex"

plist() { /usr/libexec/PlistBuddy -c "Print :$2" "$1"; }

verify_binary() {
  test "$(xcrun lipo -archs "$1")" = arm64
  local info
  info=$(xcrun vtool -show-build "$1")
  grep -Eq '^[[:space:]]*platform IOS$' <<<"$info"
  if [ "$2" = bundle ]; then
    grep -Eq '^[[:space:]]*minos 18\.0(\.0)?$' <<<"$info"
  else
    awk '$1 == "minos" { split($2, v, "."); ok = v[1] < 18 || v[1] == 18 && v[2] == 0 }
      END { exit !ok }' <<<"$info"
  fi
}

package() {
  local profile=$1 name=$2 staging="$WORK/$1" bundle ext path
  mkdir -p "$staging/Payload"
  cp -R "$APP" "$staging/Payload/"
  bundle="$staging/Payload/Gary.app"
  ext="$bundle/PlugIns/GaryShare.appex"
  python3 - "$bundle" "$profile" "$staging" <<'PY'
import plistlib
import sys
from pathlib import Path

app, profile, work = Path(sys.argv[1]), sys.argv[2], Path(sys.argv[3])
targets = [
    (app, Path("apps/ios/Gary/Resources/Gary.entitlements")),
    (app / "PlugIns/GaryShare.appex", Path("apps/ios/GaryShare/GaryShare.entitlements")),
]
for bundle, source_entitlements in targets:
    info_path = bundle / "Info.plist"
    info = plistlib.loads(info_path.read_bytes())
    signing = plistlib.loads(source_entitlements.read_bytes())
    if profile == "sidestore":
        # Personal Teams can't use APNs or Keychain Sharing. SideStore rewrites this App Group
        # from its free provisioning profile, and the extension reads the protected shared file.
        info.pop("GaryKeychainGroup", None)
        info["GarySideStoreGroup"] = "group.com.example.gary.shared"
        signing.pop("aps-environment", None)
        signing.pop("com.apple.developer.aps-environment", None)
        signing.pop("keychain-access-groups", None)
        signing["com.apple.security.application-groups"] = ["group.com.example.gary.shared"]
    else:
        groups = [group.replace("$(AppIdentifierPrefix)", "GARYPORT18.")
                  for group in signing["keychain-access-groups"]]
        signing["keychain-access-groups"] = groups
        info["GaryKeychainGroup"] = groups[0]
    info_path.write_bytes(plistlib.dumps(info, fmt=plistlib.FMT_BINARY))
    (work / f"{bundle.stem}.plist").write_bytes(plistlib.dumps(signing))
PY

  while IFS= read -r -d '' path; do
    /usr/bin/codesign --force --sign - "$path"
  done < <(find "$bundle" \( -name '*.framework' -o -name '*.dylib' \) -depth -print0)
  /usr/bin/codesign --force --sign - --entitlements "$staging/GaryShare.plist" "$ext"
  /usr/bin/codesign --force --sign - --entitlements "$staging/Gary.plist" "$bundle"

  (cd "$staging" && /usr/bin/zip -qry "$staging/$name" Payload)
  /usr/bin/unzip -tq "$staging/$name"
  /usr/bin/unzip -q "$staging/$name" -d "$staging/extracted"
  bundle="$staging/extracted/Payload/Gary.app"
  ext="$bundle/PlugIns/GaryShare.appex"
  /usr/bin/codesign --verify --deep --strict --verbose=2 "$bundle"
  test -z "$(find "$bundle" -name embedded.mobileprovision -print)"

  test "$(plist "$bundle/Info.plist" CFBundleIdentifier)" = com.example.gary
  test "$(plist "$ext/Info.plist" CFBundleIdentifier)" = com.example.gary.share
  test "$(plist "$ext/Info.plist" NSExtension:NSExtensionPointIdentifier)" = com.apple.share-services

  for path in "$bundle" "$ext"; do
    local info executable ent expected
    info="$path/Info.plist"
    test "$(plist "$info" MinimumOSVersion)" = 18.0
    test "$(plist "$info" CFBundleSupportedPlatforms:0)" = iPhoneOS
    test "$(plist "$info" NSAppTransportSecurity:NSExceptionDomains:100.64.0.0/10:NSExceptionAllowsInsecureHTTPLoads)" = true
    if /usr/libexec/PlistBuddy -c 'Print :NSAppTransportSecurity:NSAllowsLocalNetworking' "$info" >/dev/null 2>&1; then
      echo 'NSAllowsLocalNetworking must be absent from the packaged app' >&2
      exit 1
    fi
    executable=$(plist "$info" CFBundleExecutable)
    verify_binary "$path/$executable" bundle
    ent="$WORK/signed-${path##*/}.plist"
    expected="$staging/${executable}.plist"
    /usr/bin/codesign -d --entitlements - --xml "$path" > "$ent"
    python3 - "$ent" "$expected" <<'PY'
import plistlib
import sys
from pathlib import Path

actual, expected = (plistlib.loads(Path(name).read_bytes()) for name in sys.argv[1:])
assert actual == expected, f"unexpected signed entitlements: {actual}"
print(actual)
PY
  done

  while IFS= read -r -d '' path; do
    if /usr/bin/file -b "$path" | grep -q '^Mach-O'; then
      verify_binary "$path" embedded
    fi
  done < <(find "$bundle" -type f \( -path '*/Frameworks/*' -o -name '*.dylib' \) -print0)

  for resource in Assets.car memory-stage.html quiff-sprites.png quiff-sprites.json; do
    test -s "$bundle/$resource"
  done
  local font
  for font in PlusJakartaSans-{Regular,Medium,SemiBold,Bold}.ttf GeistMono-{Regular,Medium}.ttf; do
    test -s "$bundle/$font"
  done
  mv "$staging/$name" "$OUTPUT_DIR/$name"
}

package full Gary-iOS18.ipa 2>&1 | tee "$OUTPUT_DIR/full-verification.log"
package sidestore Gary-iOS18-SideStore.ipa 2>&1 | tee "$OUTPUT_DIR/sidestore-verification.log"
(cd "$OUTPUT_DIR" && shasum -a 256 Gary-iOS18.ipa Gary-iOS18-SideStore.ipa > SHA256SUMS)
