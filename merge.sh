#!/bin/bash
#
# merge.sh - 合并 wrapper.bin 和 ArceOS bin
#
# 用法: ./merge.sh <arceos.bin> <output.bin>
#

set -e

if [ $# -ne 2 ]; then
    echo "Usage: $0 <arceos.bin> <output.bin>"
    echo "Example: $0 ../examples/helloworld/helloworld_aarch64-qemu-virt.bin arceos_linux.bin"
    exit 1
fi

ARCEOS_BIN="$1"
OUTPUT_BIN="$2"
WRAPPER_BIN="wrapper.bin"
SKIP_BYTES=4168  # 0x1048 - ArceOS _start_primary 的偏移

# 检查文件
if [ ! -f "$WRAPPER_BIN" ]; then
    echo "Error: $WRAPPER_BIN not found. Run 'make' first."
    exit 1
fi

if [ ! -f "$ARCEOS_BIN" ]; then
    echo "Error: $ARCEOS_BIN not found."
    exit 1
fi

# 获取文件大小
ARCEOS_SIZE=$(stat -f%z "$ARCEOS_BIN" 2>/dev/null || stat -c%s "$ARCEOS_BIN")
WRAPPER_SIZE=$(stat -f%z "$WRAPPER_BIN" 2>/dev/null || stat -c%s "$WRAPPER_BIN")

echo "ArceOS bin size: $ARCEOS_SIZE bytes"
echo "Wrapper size: $WRAPPER_SIZE bytes"
echo "Skip bytes: $SKIP_BYTES (0x1048)"

if [ $ARCEOS_SIZE -le $SKIP_BYTES ]; then
    echo "Error: ArceOS bin is too small (less than $SKIP_BYTES bytes)"
    exit 1
fi

# 计算追加的代码大小
CODE_SIZE=$((ARCEOS_SIZE - SKIP_BYTES))
echo "Code to append: $CODE_SIZE bytes"

# 合并
# 1. 复制 wrapper.bin
cp "$WRAPPER_BIN" "$OUTPUT_BIN"

# 2. 追加 ArceOS 代码部分 (跳过前 0x1048 字节)
dd if="$ARCEOS_BIN" bs=1 skip=$SKIP_BYTES >> "$OUTPUT_BIN" 2>/dev/null

# 显示结果
FINAL_SIZE=$(stat -f%z "$OUTPUT_BIN" 2>/dev/null || stat -c%s "$OUTPUT_BIN")
echo ""
echo "Created: $OUTPUT_BIN ($FINAL_SIZE bytes)"
echo ""

# 验证
echo "Verification:"
echo "  Header (first 64 bytes):"
hexdump -C -n 64 "$OUTPUT_BIN"
echo ""
echo "  Code at 0x1048:"
hexdump -C -s 0x1048 -n 32 "$OUTPUT_BIN"
