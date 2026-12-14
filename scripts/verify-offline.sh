#!/usr/bin/env bash
# Independently verify that a TFState Guard Marketplace ZIP/JAR contains ZERO
# outbound network, HTTP, socket, or telemetry references in its plugin bytecode.
#
# Usage:
#   ./scripts/verify-offline.sh /path/to/tfstate-guard-0.1.1.zip
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <path-to-tfstate-guard.zip>" >&2
  exit 1
fi

ARCHIVE="$1"
if [ ! -f "$ARCHIVE" ]; then
  echo "Error: file not found: $ARCHIVE" >&2
  exit 1
fi

if ! command -v javap >/dev/null 2>&1; then
  echo "Error: javap (JDK) is required to inspect JVM bytecode." >&2
  exit 1
fi

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

unzip -q "$ARCHIVE" -d "$TMPDIR"
PLUGIN_JAR="$(find "$TMPDIR" -name 'tfstate-guard-*.jar' | head -n 1)"
if [ -z "$PLUGIN_JAR" ]; then
  echo "Error: could not locate tfstate-guard-*.jar inside $ARCHIVE" >&2
  exit 1
fi

echo "Inspecting plugin JAR: $(basename "$PLUGIN_JAR")"
CLASS_LIST="$TMPDIR/classes.txt"
jar tf "$PLUGIN_JAR" | grep '\.class$' | sed 's/\.class$//; s/\//./g' > "$CLASS_LIST"
CLASS_COUNT="$(wc -l < "$CLASS_LIST" | tr -d ' ')"
echo "Total compiled classes in plugin JAR: $CLASS_COUNT"

BYTECODE_DUMP="$TMPDIR/bytecode.txt"
# shellcheck disable=SC2046
javap -cp "$PLUGIN_JAR" -c -p $(cat "$CLASS_LIST") > "$BYTECODE_DUMP"

FORBIDDEN_REGEX='(java/net/|javax/net/|java/net/http/|okhttp3/|org/apache/http/|io/ktor/client/|com/intellij/util/io/HttpRequests|com/intellij/util/net/|java/rmi/|java/nio/channels/SocketChannel|java/nio/channels/DatagramChannel|sentry|amplitude|mixpanel|posthog|segment\.io|google-analytics)'

if grep -En "$FORBIDDEN_REGEX" "$BYTECODE_DUMP"; then
  echo "FAIL: Found potential network or telemetry reference in plugin bytecode!" >&2
  exit 2
else
  echo "PASS: 0 outbound network, socket, HTTP, or telemetry references found across $CLASS_COUNT classes."
fi
