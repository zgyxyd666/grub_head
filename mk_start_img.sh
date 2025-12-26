#!/bin/bash
set -e

# Paths
WRAPPER="wrapper.bin"
PAYLOAD="start/start_zero.bin"
OUTPUT="start/arceos_linux.bin"

# Check files
if [ ! -f "$WRAPPER" ]; then
    echo "Error: $WRAPPER not found in $(pwd)"
    exit 1
fi

if [ ! -f "$PAYLOAD" ]; then
    echo "Error: $PAYLOAD not found. Run build first."
    exit 1
fi

# Merge
echo "Merging $WRAPPER and $PAYLOAD into $OUTPUT..."
cat "$WRAPPER" "$PAYLOAD" > "$OUTPUT"

echo "Done. Output: $OUTPUT"
ls -l "$OUTPUT"
