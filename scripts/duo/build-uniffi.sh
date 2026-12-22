#!/bin/bash
# Copyright (c) 2026 Proton Technologies AG
#
# This file is part of Proton Mail.
#
# Proton Mail is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# Proton Mail is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with Proton Mail. If not, see https://www.gnu.org/licenses/.

# Builds the proton_app_uniffi Swift package (Rust Mail SDK) for one arm64 platform. It follows
# project/mail/rust/rust-build/build_ios_framework_uniffi.sh from github.com/ProtonMail/clients, minus the slice
# the build at hand doesn't need.
#
# Usage: build-uniffi.sh <clients-checkout> <output-package-dir>
#   SLICE=simulator (default) or SLICE=device

set -euo pipefail

CLIENTS_DIR="$(cd "$1" && pwd)"
OUT_DIR="$2"
mkdir -p "$OUT_DIR"
OUT_DIR="$(cd "$OUT_DIR" && pwd)"

case "${SLICE:-simulator}" in
    simulator) RUST_TARGET=aarch64-apple-ios-sim; PLATFORM=iphonesimulator; FRAMEWORK_MIN_OS=100 ;;
    device) RUST_TARGET=aarch64-apple-ios; PLATFORM=iphoneos; FRAMEWORK_MIN_OS=17.2 ;;
    *) echo "error: unknown SLICE $SLICE" >&2; exit 1 ;;
esac

RUST_DIR="$CLIENTS_DIR/project/mail/rust"
TARGET=proton-mail-uniffi
CRATE=mail-uniffi
LIB_NAME=mail_uniffi
CONFIG_PATH="$RUST_DIR/mail/mail-uniffi/uniffi.toml"
PROFILE="${PROFILE:-mail-ios}"
FEATURES="${CARGO_FEATURES:-stdout_logging}"
MIN_IOS_VERSION="17.2"
PACKAGE_NAME="proton_app_uniffi"

GO_VERSION="$(go version | awk '{print $3}' | sed 's/^go//')"
if [[ "$GO_VERSION" != "1.22.12" ]]; then
    echo "error: Go 1.22.12 required, found $GO_VERSION" >&2
    exit 1
fi

# The public mirror of the monorepo leaves out project/account, but the root
# Cargo.toml still lists it as a workspace member, which makes every cargo
# command fail. Drop member globs that match nothing. mail-uniffi does not
# depend on those crates; cargo then only prunes their Cargo.lock entries.
python3 - "$CLIENTS_DIR/Cargo.toml" <<'PY'
import glob, os, re, sys
path = sys.argv[1]
root = os.path.dirname(path)
lines = open(path).read().split("\n")
out = []
for line in lines:
    m = re.match(r'\s*"([^"]+)",?\s*$', line)
    if m and ("*" in m.group(1) or "/" in m.group(1)) and not glob.glob(os.path.join(root, m.group(1))):
        print(f"dropping missing workspace member {m.group(1)}")
        continue
    out.append(line)
open(path, "w").write("\n".join(out))
PY

cd "$RUST_DIR"

# The upstream script names the crate proton-mail-uniffi; at v0.165.x the
# crate is called mail-uniffi. Use whichever exists.
if cargo metadata --format-version 1 --no-deps | jq -e --arg t "$TARGET" '.packages[] | select(.name == $t)' >/dev/null; then
    CRATE="$TARGET"
fi
LIB_NAME="$(echo "$CRATE" | tr '-' '_')"
TARGET_DIR="$(cargo metadata --format-version 1 --no-deps | jq -r '.target_directory')"
CRATE_VERSION="$(cargo metadata --format-version 1 --no-deps | jq -r --arg t "$CRATE" '.packages[] | select(.name == $t) | .version')"
echo "crate=$CRATE lib=$LIB_NAME version=$CRATE_VERSION target_dir=$TARGET_DIR profile=$PROFILE"

export LIBSQLITE3_FLAGS="-DNDEBUG=1 -DSQLITE_THREADSAFE=2 -DSQLITE_DEFAULT_FILE_PERMISSIONS=0600 -DSQLITE_SECURE_DELETE"

echo "::group::cargo build $RUST_TARGET"
RUSTFLAGS="--cfg forcego" IPHONEOS_DEPLOYMENT_TARGET=$MIN_IOS_VERSION \
    cargo build --profile "$PROFILE" -p "$CRATE" --target "$RUST_TARGET" --features "$FEATURES"
echo "::endgroup::"

LIB_DIR="$TARGET_DIR/$RUST_TARGET/$PROFILE"
STATIC_LIB="$LIB_DIR/lib${LIB_NAME}.a"

TMP_DIR="$(mktemp -d)"
INCLUDE_DIR="$TMP_DIR/include"
mkdir -p "$INCLUDE_DIR"

echo "::group::uniffi bindgen"
cargo run --release -p mail-uniffi-bindgen -- generate --library "$STATIC_LIB" \
    --config "$CONFIG_PATH" --language swift --out-dir "$INCLUDE_DIR"
echo "::endgroup::"

# Framework layout, as in gen_framework() of the upstream script.
FFI_NAME="${LIB_NAME}_ffi"
FRAMEWORK="$TMP_DIR/${FFI_NAME}.framework"
mkdir -p "$FRAMEWORK/Headers" "$FRAMEWORK/Modules"
cat > "$FRAMEWORK/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>me.proton.MailUniffiFfi</string>
    <key>CFBundleName</key><string>${FFI_NAME}</string>
    <key>CFBundleVersion</key><string>${CRATE_VERSION}</string>
    <key>CFBundleShortVersionString</key><string>${CRATE_VERSION}</string>
    <key>CFBundleExecutable</key><string>${FFI_NAME}</string>
    <key>MinimumOSVersion</key><string>${FRAMEWORK_MIN_OS}</string>
    <key>CFBundleSupportedPlatforms</key><array><string>${PLATFORM}</string></array>
</dict>
</plist>
EOF
{
    echo "framework module ${FFI_NAME} {"
    for header in "$INCLUDE_DIR"/*.h; do echo "    header \"$(basename "$header")\""; done
    echo "    export *"
    echo "}"
} > "$FRAMEWORK/Modules/module.modulemap"
cp "$INCLUDE_DIR"/*.h "$FRAMEWORK/Headers/"
if [[ -f "$LIB_DIR/libgopenpgp-sys.a" ]]; then
    libtool -static -o "$FRAMEWORK/${FFI_NAME}" "$STATIC_LIB" "$LIB_DIR/libgopenpgp-sys.a"
else
    cp "$STATIC_LIB" "$FRAMEWORK/${FFI_NAME}"
fi

rm -rf "$OUT_DIR"/*
mkdir -p "$OUT_DIR/Sources/$PACKAGE_NAME"
xcodebuild -create-xcframework -framework "$FRAMEWORK" -output "$OUT_DIR/Sources/${FFI_NAME}.xcframework"

for swift in "$INCLUDE_DIR"/*.swift; do
    name="$(basename "$swift" .swift)"
    sed "s/${name}FFI/${FFI_NAME}/g" "$swift" > "$OUT_DIR/Sources/$PACKAGE_NAME/$name.swift"
done

cat > "$OUT_DIR/Package.swift" <<EOF
// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "$PACKAGE_NAME",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "$PACKAGE_NAME", targets: ["$PACKAGE_NAME", "${FFI_NAME}"]),
    ],
    targets: [
        .target(name: "$PACKAGE_NAME", dependencies: ["${FFI_NAME}"]),
        .binaryTarget(name: "${FFI_NAME}", path: "Sources/${FFI_NAME}.xcframework"),
    ]
)
EOF
echo "$CRATE_VERSION" > "$OUT_DIR/VERSION"
rm -rf "$TMP_DIR"
du -sh "$OUT_DIR"
ls -R "$OUT_DIR" | head -50
