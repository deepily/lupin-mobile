#!/usr/bin/env bash
# Runs the emulator tests in integration_test/ against the dev server on :7999.
#
# Builds each test's APK first, then boots the headless virtual device lupin-35 if no
# emulator is running, drives the pre-built APK so screenshots are saved, and shuts the
# device down again if this script booted it.
#
# The order matters: a session is capped at 8 GiB, and Gradle plus the emulator do not
# fit together. The build runs with no Gradle or Kotlin daemon left behind, and finishes
# before the emulator starts.
#
# Usage:
#   src/scripts/run-emulator-tests.sh                  # every *_emulator_test.dart
#   src/scripts/run-emulator-tests.sh <test file>      # one test
#
# Needs: the main checkout (google-services.json), membership of the kvm group,
# LUPIN_TEST_INTERACTIVE_MOCK_JOBS_EMAIL and _PASSWORD in the environment.
# Screenshots: build/emulator-screenshots/<name>.png

set -euo pipefail

REPO="$( git rev-parse --show-toplevel )"
cd "$REPO"

SDK="$HOME/Android/Sdk"
ADB="$SDK/platform-tools/adb"
AVD="lupin-35"
SERIAL="emulator-5554"
LOG="$REPO/build/emulator-screenshots/emulator.log"

if [ ! -f android/app/google-services.json ]; then
    echo "run-emulator-tests: android/app/google-services.json is missing; run this in the main checkout" >&2
    exit 2
fi
if [ -z "${LUPIN_TEST_INTERACTIVE_MOCK_JOBS_EMAIL:-}" ] || [ -z "${LUPIN_TEST_INTERACTIVE_MOCK_JOBS_PASSWORD:-}" ]; then
    echo "run-emulator-tests: set LUPIN_TEST_INTERACTIVE_MOCK_JOBS_EMAIL and _PASSWORD" >&2
    exit 2
fi
if ! getent group kvm | grep -qw "$USER"; then
    echo "run-emulator-tests: $USER is not in the kvm group; run: sudo usermod -aG kvm $USER" >&2
    exit 2
fi

mkdir -p "$( dirname "$LOG" )"

if [ $# -gt 0 ]; then
    TARGETS=( "$@" )
else
    mapfile -t TARGETS < <( ls integration_test/*_emulator_test.dart )
fi

export JAVA_HOME="$HOME/opt/jdk-21"
# One-shot Gradle and an in-process Kotlin compiler, so no daemon keeps its heap afterwards.
export GRADLE_OPTS="-Dorg.gradle.daemon=false -Dorg.gradle.jvmargs=-Xmx3g\ -XX:MaxMetaspaceSize=1g\ -XX:ReservedCodeCacheSize=256m -Dkotlin.compiler.execution.strategy=in-process -Dorg.gradle.workers.max=4"
DEFINES=(
    --dart-define=LOGIN_EMAIL="$LUPIN_TEST_INTERACTIVE_MOCK_JOBS_EMAIL"
    --dart-define=LOGIN_PASSWORD="$LUPIN_TEST_INTERACTIVE_MOCK_JOBS_PASSWORD"
)
APK_DIR="$REPO/build/emulator-apks"
mkdir -p "$APK_DIR"
for target in "${TARGETS[@]}"; do
    name="$( basename "$target" .dart )"
    echo "=== build $target"
    ./flutter.sh build apk --debug --target="$target" "${DEFINES[@]}"
    # Moved, not copied: deploy-apk-to-device.sh installs this path, and a test build must
    # never reach the phone. With it gone, a deploy fails loudly until the next real build.
    mv build/app/outputs/flutter-apk/app-debug.apk "$APK_DIR/$name.apk"
    rm -f build/app/outputs/flutter-apk/app-debug.apk.build-info
done
echo "Note: the phone APK was cleared; run src/scripts/build-apk-on-server.sh before deploying."

BOOTED_HERE=false
if ! "$ADB" devices | grep -q "^$SERIAL"; then
    echo "Booting $AVD headless..."
    # sg gives this process the kvm group even when the login shell predates the membership.
    sg kvm -c "nohup '$SDK/emulator/emulator' -avd $AVD -no-window -no-audio -no-boot-anim \
        -gpu swiftshader_indirect -no-snapshot-save -memory 3072 > '$LOG' 2>&1 &"
    BOOTED_HERE=true
fi

cleanup() {
    if [ "$BOOTED_HERE" = true ]; then
        echo "Shutting down $AVD..."
        "$ADB" -s "$SERIAL" emu kill > /dev/null 2>&1 || true
    fi
}
trap cleanup EXIT

echo "Waiting for $SERIAL to finish booting..."
"$ADB" -s "$SERIAL" wait-for-device
for _ in $( seq 1 120 ); do
    [ "$( "$ADB" -s "$SERIAL" shell getprop sys.boot_completed 2> /dev/null | tr -d '\r' )" = "1" ] && break
    sleep 2
done
[ "$( "$ADB" -s "$SERIAL" shell getprop sys.boot_completed | tr -d '\r' )" = "1" ] || { echo "boot timed out" >&2; exit 1; }

STATUS=0
for target in "${TARGETS[@]}"; do
    name="$( basename "$target" .dart )"
    echo "=== drive $target"
    ./flutter.sh drive \
        --driver=test_driver/integration_test.dart \
        --target="$target" \
        --use-application-binary="$APK_DIR/$name.apk" \
        -d "$SERIAL" \
        || STATUS=1
done

ls -1 build/emulator-screenshots/*.png 2> /dev/null || true
exit $STATUS
