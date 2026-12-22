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

# Builds the app for real iPhones (Sideload configuration, unsigned) and packs it as an .ipa for re-signing.
# Output: build/ProtonMail-sideload-unsigned.ipa

set -uo pipefail
mkdir -p build/logs
LOG=build/logs/build-device.log

cp scripts/duo/uniffi-extras/*.swift ProtonPackages/proton_app_uniffi/Sources/proton_app_uniffi/

xcodebuild build \
    -project ProtonMail.xcodeproj \
    -scheme ProtonMail \
    -configuration Sideload \
    -destination "generic/platform=iOS" \
    -derivedDataPath build/DerivedData \
    -clonedSourcePackagesDirPath build/SourcePackages \
    -skipMacroValidation -skipPackagePluginValidation \
    COMPILER_INDEX_STORE_ENABLE=NO \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
    > "$LOG" 2>&1
STATUS=$?
grep -aE ": (fatal )?error: |^ld: |Undefined symbol" "$LOG" | sed -E 's#^.*/(Modules|DuoShims)/#\1/#' | sort -u > build/logs/errors.txt || true
grep -aE "^\*\* BUILD" "$LOG" | tail -1 > build/logs/result.txt || true
if [ $STATUS -ne 0 ]; then
    tail -30 "$LOG"; head -100 build/logs/errors.txt
    exit $STATUS
fi

set -e
APP=build/DerivedData/Build/Products/Sideload-iphoneos/ProtonMail.app
rm -rf build/ipa && mkdir -p build/ipa/Payload
ditto "$APP" build/ipa/Payload/ProtonMail.app
APP=build/ipa/Payload/ProtonMail.app

# The Rust SDK is a static library inside a framework; its code is already linked into the app. A static archive
# left in Frameworks/ would make installation fail.
for framework in "$APP"/Frameworks/*.framework; do
    [ -d "$framework" ] || continue
    binary="$framework/$(basename "$framework" .framework)"
    if [ ! -f "$binary" ] || file "$binary" | grep -q 'ar archive'; then
        echo "removing static framework $(basename "$framework")"
        rm -rf "$framework"
    fi
done

{
    echo "### Sideload build"
    echo '```'
    /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' -c 'Print :CFBundleShortVersionString' \
        -c 'Print :MinimumOSVersion' -c 'Print :DTSDKName' "$APP/Info.plist"
    for appex in "$APP"/PlugIns/*.appex; do
        echo "$(basename "$appex"): $(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$appex/Info.plist")"
    done
    file "$APP/ProtonMail"
    ls "$APP/Frameworks" 2>/dev/null
    du -sh "$APP"
    echo '```'
} | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}" | tee build/logs/ipa.txt

file "$APP/ProtonMail" | grep -q 'arm64'
xcrun vtool -show-build "$APP/ProtonMail" | grep -q 'platform IOS$'

(cd build/ipa && zip -qry ../ProtonMail-sideload-unsigned.ipa Payload)
ls -la build/ProtonMail-sideload-unsigned.ipa
