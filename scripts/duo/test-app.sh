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

# Runs the app's unit and snapshot tests on the iPhone Duo simulator. By default it runs the tests added
# for the Duo layout; pass more -only-testing filters (or none: DUO_TESTS=all) to widen it.
# Snapshot reference images that don't exist yet are recorded into the source tree (the test reports a failure
# the first time); they are collected into build/new-snapshots for review.

set -uo pipefail
mkdir -p build/logs

FILTERS=()
if [ "${DUO_TESTS:-duo}" = "duo" ]; then
    FILTERS=(-only-testing:ProtonMailTest/MailLayoutTests -only-testing:ProtonMailTest/MailSplitLayoutSnapshotTests \
        -only-testing:InboxCoreTests/ProvisioningProfileTests)
fi

xcodebuild test \
    -project ProtonMail.xcodeproj \
    -scheme AllUnitAndSnapshotTests \
    -destination "${DUO_DESTINATION:-platform=iOS Simulator,name=iPhone Duo,OS=27.1}" \
    -derivedDataPath build/DerivedData \
    -clonedSourcePackagesDirPath build/SourcePackages \
    -skipMacroValidation -skipPackagePluginValidation \
    -resultBundlePath build/logs/Tests.xcresult \
    COMPILER_INDEX_STORE_ENABLE=NO \
    CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM= \
    PROVISIONING_PROFILE_SPECIFIER= AD_HOC_CODE_SIGNING_ALLOWED=YES \
    "${FILTERS[@]}" \
    > build/logs/test.log 2>&1
STATUS=$?

grep -aE ": (fatal )?error: " build/logs/test.log | sed -E 's#^.*/(Modules|DuoShims)/#\1/#' | sort -u > build/logs/test-errors.txt || true
grep -aE "(Test (Suite|Case|run)|✔|✘|passed|failed).*" build/logs/test.log | grep -av '^\s*$' | tail -80 > build/logs/test-summary.txt || true

mkdir -p build/new-snapshots
git ls-files --others --exclude-standard -- 'Modules/**/__Snapshots__/*' | while read -r f; do
    mkdir -p "build/new-snapshots/$(dirname "$f")"
    cp "$f" "build/new-snapshots/$f"
done

{
    echo "### Duo tests: exit $STATUS"
    echo '```'
    cat build/logs/test-summary.txt
    head -50 build/logs/test-errors.txt
    echo '```'
} >> "${GITHUB_STEP_SUMMARY:-/dev/stdout}"
tail -40 build/logs/test.log
exit $STATUS
