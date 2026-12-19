#!/bin/sh
# Build Sudoku J2ME into dist/SudokuJ2ME-<version>.{jar,jad,zip}.
#
# Requirements:
#   - a JDK (javac and jar on PATH, or set JAVA_HOME)
#   - CLDC 1.1 API jar, path in $CLDC_JAR
#   - MIDP 2.0 API jar, path in $MIDP_JAR
#   - optional extra API jars (for example JSR-75), colon-separated, in $JSR75_JARS
#
# Example:
#   CLDC_JAR=/path/to/cldc11.jar \
#   MIDP_JAR=/path/to/midp21.jar \
#   ./build.sh
#
# The script only builds the artifacts; it does not launch an emulator.

set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
cd "$HERE"

if [ -n "${JAVA_HOME:-}" ]; then
  JAVAC="$JAVA_HOME/bin/javac"
  JAR="$JAVA_HOME/bin/jar"
else
  JAVAC=javac
  JAR=jar
fi

for tool in "$JAVAC" "$JAR"; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "error: $tool not found; install a JDK or set JAVA_HOME" >&2
    exit 1
  fi
done

if [ -z "${CLDC_JAR:-}" ] || [ -z "${MIDP_JAR:-}" ]; then
  echo "error: CLDC_JAR and MIDP_JAR must point to CLDC 1.1 and MIDP 2.0 API jars" >&2
  echo "example: CLDC_JAR=/path/cldc11.jar MIDP_JAR=/path/midp21.jar ./build.sh" >&2
  exit 1
fi
for api in "$CLDC_JAR" "$MIDP_JAR"; do
  if [ ! -f "$api" ]; then
    echo "error: API jar not found: $api" >&2
    exit 1
  fi
done

API_CP=$CLDC_JAR:$MIDP_JAR
if [ -n "${JSR75_JARS:-}" ]; then
  API_CP=$API_CP:$JSR75_JARS
fi

VER=$(sed -n 's/^MIDlet-Version:[[:space:]]*//p' MANIFEST.MF | tr -d '\r' | head -n 1)
if [ -z "$VER" ]; then
  echo "error: MIDlet-Version missing from MANIFEST.MF" >&2
  exit 1
fi
APP_NAME=SudokuJ2ME
APP=$APP_NAME-$VER

WORK=$(mktemp -d "${TMPDIR:-/tmp}/sudoku-j2me.XXXXXX")
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/classes"

# Compile to Java 8 bytecode (JDK 9+ uses --release; JDK 8 uses -source/-target).
if "$JAVAC" --help 2>&1 | grep -q -- '--release'; then
  "$JAVAC" --release 8 -encoding UTF-8 -nowarn -cp "$API_CP" -d "$WORK/classes" src/*.java
else
  "$JAVAC" -source 8 -target 8 -encoding UTF-8 -nowarn -cp "$API_CP" -d "$WORK/classes" src/*.java
fi

# Older CLDC 1.1 devices and emulators expect class file major version <= 48
# (Java 1.4). The sources avoid Java 5+ features, so lowering the major
# version from 52 to 48 is safe.
find "$WORK/classes" -name '*.class' | while IFS= read -r class_file; do
  printf '\000\060' | dd of="$class_file" bs=1 seek=6 count=2 conv=notrunc 2>/dev/null
done

cp -R res/. "$WORK/classes/"

"$JAR" cfm "$WORK/$APP.jar" MANIFEST.MF -C "$WORK/classes" .

awk '1' MANIFEST.MF > "$WORK/$APP.jad"
printf 'MIDlet-Jar-URL: %s\n' "$APP.jar" >> "$WORK/$APP.jad"
printf 'MIDlet-Jar-Size: %s\n' "$(wc -c < "$WORK/$APP.jar" | tr -d ' ')" >> "$WORK/$APP.jad"

(cd "$WORK" && "$JAR" cfM "$APP.zip" "$APP.jad" "$APP.jar")

mkdir -p dist
cp "$WORK/$APP.jar" "$WORK/$APP.jad" "$WORK/$APP.zip" dist/
echo "built dist/$APP.jar"
echo "built dist/$APP.jad"
echo "built dist/$APP.zip"
