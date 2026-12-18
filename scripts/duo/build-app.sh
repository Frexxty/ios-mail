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

# Builds the app (Debug, code signing off) for the iPhone Duo simulator and writes a short error summary
# to build/logs/errors.txt and the GitHub step summary.

set -uo pipefail

mkdir -p build/logs

# Helpers that Proton's internal SDK package ships next to the generated bindings (see the file header).
cp scripts/duo/uniffi-extras/*.swift ProtonPackages/proton_app_uniffi/Sources/proton_app_uniffi/
LOG=build/logs/build.log

xcodebuild build \
    -project ProtonMail.xcodeproj \
    -scheme ProtonMail \
    -configuration Debug \
    -destination "${DUO_DESTINATION:-platform=iOS Simulator,name=iPhone Duo,OS=27.1}" \
    -derivedDataPath build/DerivedData \
    -clonedSourcePackagesDirPath build/SourcePackages \
    -skipMacroValidation \
    -skipPackagePluginValidation \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGN_IDENTITY="" \
    COMPILER_INDEX_STORE_ENABLE=NO \
    > "$LOG" 2>&1
STATUS=$?

grep -aE ": (fatal )?error: " "$LOG" | sed -E 's#^.*/(Modules|DuoShims)/#\1/#' | sort -u > build/logs/errors.txt || true
grep -aE "^\*\* BUILD" "$LOG" | tail -1 > build/logs/result.txt || true

{
    echo "### App build: $(cat build/logs/result.txt)"
    echo
    echo "Errors: $(wc -l < build/logs/errors.txt)"
    echo
    echo '```'
    head -200 build/logs/errors.txt
    echo '```'
} >> "${GITHUB_STEP_SUMMARY:-/dev/stdout}"

echo "---- last lines ----"
tail -30 "$LOG"
echo "---- errors ($(wc -l < build/logs/errors.txt)) ----"
head -300 build/logs/errors.txt
exit $STATUS
