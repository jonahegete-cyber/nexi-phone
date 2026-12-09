#!/usr/bin/env bash
set -euo pipefail

# Reproducible upstream pin. Update only after reviewing upstream changes.
UTM_REPO="https://github.com/utmapp/UTM.git"
UTM_COMMIT="3d4b8d8cb1ce93a8b1a9610695c12487685f0c15"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="${ROOT}/.build/UTM"
OUT="${ROOT}/.build/UTM-SE"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "ERROR: Building the iOS app requires macOS and Xcode." >&2
  exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "ERROR: Xcode command line tools are required." >&2
  exit 1
fi

if [[ ! -d "${WORK}/.git" ]]; then
  mkdir -p "$(dirname "${WORK}")"
  git clone --recursive "${UTM_REPO}" "${WORK}"
fi

git -C "${WORK}" fetch origin
git -C "${WORK}" checkout "${UTM_COMMIT}"
git -C "${WORK}" submodule update --init --recursive

if [[ ! -d "${WORK}/ios-tci-arm64" ]]; then
  cat >&2 <<'MSG'
Missing UTM iOS-SE dependency sysroot.
Download the matching ios-tci-arm64 Sysroot artifact from the UTM project's
GitHub Actions workflow and extract its contents into the UTM source root:
  .build/UTM/ios-tci-arm64
See NEXWindows/UTM_INTEGRATION.md for the upstream build documentation.
MSG
  exit 2
fi

mkdir -p "${OUT}"
"${WORK}/scripts/build_utm.sh" \
  -k iphoneos \
  -s iOS-SE \
  -a arm64 \
  -o "${OUT}"

echo
echo "Build archive output: ${OUT}"
echo "NOTE: This is an upstream UTM-SE build archive, not yet a branded or signed NEXWindows IPA."
