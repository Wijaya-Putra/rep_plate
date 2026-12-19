# Release

One command builds a signed APK and publishes it as a GitHub Release.

## One-time setup

1. Make the key outside the repo (`C:\Users\Jaya\keys\rep_plate.jks`). Back it up in a second place.
   If the key is lost, no new release can install over the old ones.
2. Copy `android/key.properties.example` to `android/key.properties`.
3. Put the real passwords in `android/key.properties`. Git ignores this file.

## Each release

1. Commit all work on `main`.
2. Run `powershell -ExecutionPolicy Bypass -File tool/release.ps1 -Notes "What changed"`.
3. The script raises the build number, builds the APK for 64-bit ARM phones only, tags, pushes and creates the Release.

## Install on the phone

1. Open the Release page on the phone.
2. Download the APK and open it.
3. A release signed with the same key installs over an older one.
   The first install over a debug build needs an uninstall first, because the key differs.
