#!/usr/bin/env bash
# Opt-in Flutter + Android toolchain (analyze, format, unit tests, Android APK/AAB).
#   scripts/codespaces/install-flutter.sh [--accept-android-licenses]
# Not part of the dev container image: it adds several GB of storage (billed)
# and minutes to every Codespace creation. Run it only when you work on the app.
#
# Linux Codespaces cannot run an iOS simulator or build an iOS app (both need
# macOS and Xcode), and there is no Android emulator (no KVM). Build the APK
# here and install it on a phone or an emulator elsewhere.
#
# The Flutter version is read from .github/workflows/mobile.yml so the Codespace
# and CI cannot drift apart. Android SDK licences are accepted only when you pass
# --accept-android-licenses, i.e. when you have read them.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
# shellcheck source=lib.sh
. "$ROOT/scripts/codespaces/lib.sh"

ACCEPT_LICENSES=0
[ "${1:-}" = "--accept-android-licenses" ] && ACCEPT_LICENSES=1

FLUTTER_VERSION=$(sed -nE "s/^ *FLUTTER_VERSION: *'([^']+)'.*/\1/p" "$ROOT/.github/workflows/mobile.yml" | head -n 1)
[ -n "$FLUTTER_VERSION" ] || fail "Could not read FLUTTER_VERSION from .github/workflows/mobile.yml"

FLUTTER_HOME="$HOME/flutter"
JAVA_HOME_DIR="$HOME/jdk-21"
ANDROID_HOME_DIR="$HOME/android-sdk"
# Android command-line tools build number: check the current one at
# https://developer.android.com/studio#command-line-tools-only before relying on it.
CMDLINE_TOOLS_ZIP="commandlinetools-linux-11076708_latest.zip"

if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
  info "Installing Flutter $FLUTTER_VERSION into $FLUTTER_HOME ..."
  git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_HOME"
fi

if [ ! -x "$JAVA_HOME_DIR/bin/java" ]; then
  info "Installing Temurin JDK 21 (Android Gradle Plugin 9 needs 17 or newer) ..."
  mkdir -p "$JAVA_HOME_DIR"
  curl -fsSL "https://api.adoptium.net/v3/binary/latest/21/ga/linux/x64/jdk/hotspot/normal/eclipse" |
    tar -xz -C "$JAVA_HOME_DIR" --strip-components=1
fi

if [ ! -x "$ANDROID_HOME_DIR/cmdline-tools/latest/bin/sdkmanager" ]; then
  info "Installing Android command-line tools into $ANDROID_HOME_DIR ..."
  tmp=$(mktemp -d)
  curl -fsSL -o "$tmp/tools.zip" "https://dl.google.com/android/repository/$CMDLINE_TOOLS_ZIP"
  mkdir -p "$ANDROID_HOME_DIR/cmdline-tools"
  unzip -q "$tmp/tools.zip" -d "$tmp"
  mv "$tmp/cmdline-tools" "$ANDROID_HOME_DIR/cmdline-tools/latest"
  rm -r "$tmp"
fi

MARK="# >>> hospital-automate flutter >>>"
if ! grep -qF "$MARK" "$HOME/.bashrc" 2>/dev/null; then
  cat >>"$HOME/.bashrc" <<RC
$MARK
export JAVA_HOME="$JAVA_HOME_DIR"
export ANDROID_HOME="$ANDROID_HOME_DIR"
export PATH="$FLUTTER_HOME/bin:\$JAVA_HOME/bin:\$ANDROID_HOME/cmdline-tools/latest/bin:\$ANDROID_HOME/platform-tools:\$PATH"
# <<< hospital-automate flutter <<<
RC
  ok "Added Flutter, JDK and Android SDK to ~/.bashrc (open a new terminal)"
fi

export JAVA_HOME="$JAVA_HOME_DIR" ANDROID_HOME="$ANDROID_HOME_DIR"
export PATH="$FLUTTER_HOME/bin:$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

flutter config --no-analytics >/dev/null
if [ "$ACCEPT_LICENSES" -eq 1 ]; then
  yes | sdkmanager --licenses >/dev/null || true
  flutter config --android-sdk "$ANDROID_HOME_DIR" >/dev/null
  ok "Android SDK licences accepted (you passed --accept-android-licenses)"
else
  warn "Android SDK licences NOT accepted. APK builds need them: read them with"
  warn "  $ANDROID_HOME_DIR/cmdline-tools/latest/bin/sdkmanager --licenses"
  warn "then re-run this script with --accept-android-licenses."
fi

(cd "$ROOT/hospital-automate-mobile" && flutter pub get)
ok "Flutter $FLUTTER_VERSION ready. Try, from hospital-automate-mobile/:"
echo "    dart format --output=none --set-exit-if-changed lib test"
echo "    flutter analyze && flutter test"
echo "    flutter build apk --debug      (needs the Android licences)"
