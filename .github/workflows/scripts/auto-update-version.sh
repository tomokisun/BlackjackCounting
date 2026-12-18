#!/bin/bash
set -euo pipefail
# Keep the generated project and XcodeGen in sync with the four-digit App Store version.
version=$(date '+%Y.%m.%d' | sed 's/\.0/./g')
project="BlackjackCounting.xcodeproj/project.pbxproj"
sed -i '' -E "s/(MARKETING_VERSION = )[0-9.]+;/\\1$version;/" "$project"
sed -i '' -E "s/(MARKETING_VERSION: )\"[0-9.]+\"/\\1\"$version\"/" project.yml
grep -Fq "MARKETING_VERSION = $version;" "$project"
grep -Fq "MARKETING_VERSION: \"$version\"" project.yml
printf 'MARKETING_VERSION = %s\n' "$version"
