# /sync-version <version>

Synchronizes the version string across both configuration files (`pubspec.yaml`, `android/build.gradle.kts`) and updates the changelog.

## Usage
`/sync-version 1.4.2`

## Procedure
1. Parse the target version `<version>` provided in the argument.
2. Update `pubspec.yaml`: `version: <version>`.
3. Update `android/build.gradle.kts`: `version = "<version>"`.
4. Check if `CHANGELOG.md` already has `## <version>`. If not, add a placeholder section at the top.
5. Run `bash .claude/hooks/check-versions.sh` to confirm synchronization.
