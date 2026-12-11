#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# Extract version from pubspec.yaml
PUBSPEC_VERSION=$(grep '^version:' "$ROOT_DIR/pubspec.yaml" | head -n 1 | awk '{print $2}' | tr -d '\r')

# Extract version from android/build.gradle.kts
GRADLE_VERSION=$(grep '^version = "' "$ROOT_DIR/android/build.gradle.kts" | head -n 1 | sed -E 's/version = "([^"]+)"/\1/' | tr -d '\r')

# iOS is Swift Package Manager only (no podspec), so it carries no version string.
if [[ -e "$ROOT_DIR/ios/better_player_plus.podspec" ]]; then
  echo "❌ ERROR: ios/better_player_plus.podspec exists, but the plugin is SPM only."
  exit 1
fi

echo "Checking better_player_plus synchronized versioning:"
echo " - pubspec.yaml:                $PUBSPEC_VERSION"
echo " - android/build.gradle.kts:    $GRADLE_VERSION"

if [[ -z "$PUBSPEC_VERSION" || "$PUBSPEC_VERSION" != "$GRADLE_VERSION" ]]; then
  echo ""
  echo "❌ ERROR: Versions are out of sync!"
  echo "Please ensure pubspec.yaml and android/build.gradle.kts have identical versions."
  exit 1
fi

echo ""
echo "✅ Both files are synchronized at version $PUBSPEC_VERSION."
exit 0
