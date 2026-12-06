#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_PATH="${ROOT_DIR}/LiterateFiesta.xcodeproj"
DERIVED_DATA_PATH="${ROOT_DIR}/.build/DerivedData"
APP_PATH="${DERIVED_DATA_PATH}/Build/Products/Debug-iphonesimulator/LiterateFiesta.app"
SCHEME="LiterateFiesta"
BUNDLE_ID="com.acebooogy333.literatefiesta"
IOS_VERSION="27.1"
DEVICE_NAME="Literate Fiesta"

if [[ "$(uname -s)" != "Darwin" ]]; then
    printf 'error: run.sh requires macOS with Xcode installed.\n' >&2
    exit 1
fi

for tool in xcodebuild xcrun open; do
    if ! command -v "${tool}" >/dev/null 2>&1; then
        printf 'error: %s is unavailable. Select a full Xcode installation with xcode-select.\n' "${tool}" >&2
        exit 1
    fi
done

runtime_identifier() {
    xcrun simctl list runtimes | awk -v runtime="iOS ${IOS_VERSION}" '
        index($0, runtime " (") == 1 {
            print $NF
            exit
        }
    '
}

RUNTIME_ID="$(runtime_identifier)"
if [[ -z "${RUNTIME_ID}" ]]; then
    printf 'Downloading the iOS %s Simulator runtime. This can take several minutes.\n' "${IOS_VERSION}"
    xcodebuild -downloadPlatform iOS -buildVersion "${IOS_VERSION}"
    RUNTIME_ID="$(runtime_identifier)"
fi

if [[ -z "${RUNTIME_ID}" ]]; then
    printf 'error: the iOS %s Simulator runtime is still unavailable after downloading it.\n' "${IOS_VERSION}" >&2
    exit 1
fi

DEVICE_UDID="$(
    xcrun simctl list devices available | awk -v section="-- iOS ${IOS_VERSION} --" -v name="${DEVICE_NAME}" '
        $0 == section {
            wanted = 1
            next
        }
        /^-- / {
            wanted = 0
        }
        wanted {
            line = $0
            sub(/^[[:space:]]*/, "", line)
            if (index(line, name " (") == 1 && match(line, /\([0-9A-Fa-f-]+\)/)) {
                print substr(line, RSTART + 1, RLENGTH - 2)
                exit
            }
        }
    '
)"

if [[ -z "${DEVICE_UDID}" ]]; then
    DEVICE_TYPE_IDS="$(
        xcrun simctl list devicetypes | awk '
            /^[[:space:]]*iPhone / && match($0, /\(com\.apple\.CoreSimulator\.SimDeviceType\.[^)]*\)[[:space:]]*$/) {
                identifiers[++count] = substr($0, RSTART + 1, RLENGTH - 2)
            }
            END {
                for (i = count; i > 0; i--) {
                    print identifiers[i]
                }
            }
        '
    )"

    if [[ -z "${DEVICE_TYPE_IDS}" ]]; then
        printf 'error: no iPhone Simulator device type is available.\n' >&2
        exit 1
    fi

    printf 'Creating the %s simulator for iOS %s.\n' "${DEVICE_NAME}" "${IOS_VERSION}"
    while IFS= read -r DEVICE_TYPE_ID; do
        if DEVICE_UDID="$(xcrun simctl create "${DEVICE_NAME}" "${DEVICE_TYPE_ID}" "${RUNTIME_ID}" 2>/dev/null)"; then
            if [[ -n "${DEVICE_UDID}" ]]; then
                break
            fi
        fi
        DEVICE_UDID=""
    done <<< "${DEVICE_TYPE_IDS}"

    if [[ -z "${DEVICE_UDID}" ]]; then
        printf 'error: no available iPhone Simulator device type supports iOS %s.\n' "${IOS_VERSION}" >&2
        exit 1
    fi
fi

printf 'Booting simulator %s.\n' "${DEVICE_UDID}"
xcrun simctl bootstatus "${DEVICE_UDID}" -b
open -a Simulator

xcodebuild \
    -project "${PROJECT_PATH}" \
    -scheme "${SCHEME}" \
    -configuration Debug \
    -destination "platform=iOS Simulator,id=${DEVICE_UDID}" \
    -derivedDataPath "${DERIVED_DATA_PATH}" \
    DEVELOPMENT_TEAM="" \
    CODE_SIGNING_ALLOWED=NO \
    build

if [[ ! -d "${APP_PATH}" ]]; then
    printf 'error: the build finished without producing %s.\n' "${APP_PATH}" >&2
    exit 1
fi

xcrun simctl install "${DEVICE_UDID}" "${APP_PATH}"
xcrun simctl launch "${DEVICE_UDID}" "${BUNDLE_ID}"
printf 'Literate Fiesta is running on the iOS %s Simulator.\n' "${IOS_VERSION}"
