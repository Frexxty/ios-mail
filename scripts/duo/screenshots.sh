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

# Installs the simulator build on a fresh iPhone Duo simulator, runs the Debug-only demo mode (-DuoDemo) and
# captures the outer (folded) and inner (unfolded) displays. Folding and rotating use duoctl
# (github.com/skarol/duoctl), because simctl has no hinge command.
#
# Usage: screenshots.sh <path to ProtonMail.app> <output dir>

set -euo pipefail

APP="$1"
OUT="$2"
BUNDLE_ID="ch.protonmail.protonmail"
RUNTIME="${DUO_RUNTIME:-com.apple.CoreSimulator.SimRuntime.iOS-27-1}"
mkdir -p "$OUT/raw"

log() { echo "[$(date +%T)] $*"; }

UDID=$(xcrun simctl create duo-shots "iPhone Duo" "$RUNTIME")
export DUOCTL_UDID="$UDID"
log "simulator $UDID"
xcrun simctl boot "$UDID"
xcrun simctl bootstatus "$UDID" -b
xcrun simctl io "$UDID" enumerate > "$OUT/raw/displays.txt" 2>&1 || true
duoctl state | tee "$OUT/raw/state-boot.json"

xcrun simctl install "$UDID" "$APP"
# The composer asks for Contacts access, and the first keyboard shows a swipe-typing tip. Both would cover the
# screenshots, so answer them up front.
xcrun simctl privacy "$UDID" grant contacts "$BUNDLE_ID" || true
xcrun simctl spawn "$UDID" defaults write com.apple.keyboard.preferences DidShowContinuousPathIntroduction -bool true || true
xcrun simctl spawn "$UDID" defaults write com.apple.Preferences DidShowContinuousPathIntroduction -bool true || true
xcrun simctl spawn "$UDID" defaults write com.apple.keyboard.preferences KeyboardContinuousPathEnabled -bool false || true
# From here on keep going when one step fails, so one bad fold doesn't cost every other screenshot.
set +e
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 \
    --wifiBars 3 --cellularBars 4 || true

settle() { sleep "${1:-4}"; }

# A display that isn't lit returns an all-black PNG with exit status 0. Black PNGs compress to a few KB,
# so treat anything that small as a failed capture.
check_not_black() {
    local file="$1" size
    size=$(stat -f%z "$file")
    if [ "$size" -lt 40000 ]; then
        log "WARNING: $file is only $size bytes, probably black"
        return 1
    fi
}

shot() {
    local name="$1"
    duoctl state > "$OUT/raw/$name.state.json" || true
    duoctl screenshot "$OUT/$name.png"
    check_not_black "$OUT/$name.png" || duoctl screenshot "$OUT/$name.png"
    log "captured $name ($(stat -f%z "$OUT/$name.png") bytes): $(tr -d '\n' < "$OUT/raw/$name.state.json")"
}

launch_demo() {
    xcrun simctl terminate "$UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
    xcrun simctl launch "$UDID" "$BUNDLE_ID" -DuoDemo YES "$@"
    settle 8
}

# State comes from launch arguments (see DuoDemoStore.applyLaunchArguments): simctl openurl shows an
# "Open in Proton Mail?" prompt for custom URL schemes.

# 1. Folded: outer display, phone layout with the vertical bar.
duoctl close --duration 0.6
launch_demo
shot 01-outer-mailbox

# 2. Unfold: inner display, default orientation landscape (vertical bar on).
duoctl open --duration 0.8
settle 6
shot 02a-inner-split-empty
launch_demo -DuoDemoOpen 1
shot 02-inner-split-conversation
# Same, forcing all three columns, to compare with the width-based default.
launch_demo -DuoDemoOpen 1 -DuoThreeColumnMinWidth 1
shot 02b-inner-three-columns-forced

# 3. Inner display rotated to portrait (horizontal bars in portrait).
duoctl rotate portrait || log "rotate portrait failed"
settle 5
shot 03-inner-portrait
duoctl rotate landscape || log "rotate landscape failed"
settle 4

# 4. Book pose.
duoctl hinge 127 --duration 0.6
settle 5
shot 04-book-pose
duoctl open --duration 0.6
settle 4

# 5. Composer on the inner display (trailing sheet with its own vertical bar).
launch_demo -DuoDemoOpen 1 -DuoDemoCompose YES
settle 3
shot 05-inner-composer

# 6. State kept across fold/unfold: a conversation open unfolded, then fold, then unfold again.
launch_demo -DuoDemoOpen 2
shot 06a-inner-before-fold
duoctl close --duration 0.6
settle 6
shot 06b-outer-after-fold
duoctl open --duration 0.6
settle 6
shot 06c-inner-after-unfold

# 7. Selection mode on the outer display (select all + list actions in the vertical bar).
duoctl close --duration 0.6
launch_demo -DuoDemoSelect YES
shot 07-outer-selection

# Conversation on the outer display (detail actions in the vertical bar).
launch_demo -DuoDemoOpen 1
shot 07b-outer-conversation

# 8. "Before": same build with the split layout disabled, i.e. the phone UI stretched on the inner display.
duoctl open --duration 0.6
launch_demo -DuoDemoPhoneLayout YES
shot 08-before-inner-phone-layout
launch_demo -DuoDemoPhoneLayout YES -DuoDemoOpen 1
shot 08b-before-inner-phone-layout-conversation

# 9. The real app without demo mode: the sign-in stub (private login package not available).
xcrun simctl terminate "$UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
xcrun simctl launch "$UDID" "$BUNDLE_ID"
settle 10
shot 09-inner-real-app-signin-stub

xcrun simctl spawn "$UDID" log show --last 10m --predicate 'process == "ProtonMail"' --style compact \
    > "$OUT/raw/app-log.txt" 2>&1 || true
log "done"
ls -la "$OUT"
