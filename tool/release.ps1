# Builds a signed APK and publishes it as a GitHub Release.
# Usage: powershell -ExecutionPolicy Bypass -File tool/release.ps1 [-Notes "text"]   (run from the repo root)
param([string]$Notes = "")
$ErrorActionPreference = "Stop"

if (-not (Test-Path android/key.properties)) { throw "android/key.properties is missing. See docs/release.md." }
if (git status --porcelain --untracked-files=no) { throw "Working tree has uncommitted changes. Commit first." }

# Raise the build number by 1 so a newer release installs over an older one.
$pub = Get-Content pubspec.yaml -Raw
if ($pub -notmatch '(?m)^version:\s*(\d+\.\d+\.\d+)\+(\d+)\s*$') { throw "Cannot read version in pubspec.yaml." }
$name = $Matches[1]; $build = [int]$Matches[2] + 1
$pub = $pub -replace '(?m)^version:.*$', "version: $name+$build"
# No BOM: Windows PowerShell 5.1 Set-Content would add one.
[IO.File]::WriteAllText("$PWD/pubspec.yaml", $pub, (New-Object Text.UTF8Encoding $false))

# arm64 only: smaller file, fits nearly all phones from the last 8 years.
flutter build apk --release --target-platform android-arm64
if ($LASTEXITCODE) { git checkout pubspec.yaml; throw "Build failed. Version change undone." }

$tag = "v$name+$build"
git commit -am "Release $tag"
git tag $tag
git push origin HEAD $tag

$apk = "build/app/outputs/flutter-apk/rep_plate-$tag.apk"
Copy-Item build/app/outputs/flutter-apk/app-release.apk $apk
gh release create $tag $apk --title $tag --notes $Notes
