#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd -P)"
ANDROID_DIR="$PROJECT_DIR/android"

if [[ ! -x "$ANDROID_DIR/gradlew" ]]; then
  echo "Android project not found. Run 'npm run android:add' first." >&2
  exit 1
fi

# Gradle 8.11.1 cannot run on Java 25. Keep a compatible explicit JDK,
# otherwise prefer Java 21 when it is installed and fall back to java on PATH.
JAVA_MAJOR=""
if [[ -n "${JAVA_HOME:-}" && -x "$JAVA_HOME/bin/java" ]]; then
  JAVA_MAJOR="$("$JAVA_HOME/bin/java" -version 2>&1 | sed -nE 's/.*version "([0-9]+).*/\1/p' | head -n1)"
fi

if [[ -z "$JAVA_MAJOR" || "$JAVA_MAJOR" -gt 24 ]]; then
  for candidate in \
    /usr/lib/jvm/temurin-21-jdk-amd64 \
    /usr/lib/jvm/java-21-openjdk-amd64 \
    /usr/lib/jvm/java-21-openjdk; do
    if [[ -x "$candidate/bin/java" ]]; then
      export JAVA_HOME="$candidate"
      break
    fi
  done
fi

npm --prefix "$PROJECT_DIR" run android:sync
"$ANDROID_DIR/gradlew" -p "$ANDROID_DIR" assembleDebug "$@"
