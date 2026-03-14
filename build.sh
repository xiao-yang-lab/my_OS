#!/bin/bash
# MyOS 编译和运行脚本（WSL2）

set -e  # 出错时退出

echo "======================================"
echo "  MyOS 编译和运行脚本"
echo "======================================"
echo ""

# 检查必需的工具
echo "检查必需工具..."
for tool in gcc nasm ld make qemu-system-i386; do
    if ! command -v $tool &> /dev/null; then
        echo "❌ 找不到 $tool"
        echo "请运行: sudo apt install build-essential nasm qemu-system-x86 gcc-multilib"
        exit 1
    fi
done
echo "✓ 所有工具已找到"
echo ""

# 编译
echo "开始编译..."
make clean
make all
echo "✓ 编译完成"
echo ""

# 运行
echo "启动 QEMU..."
echo "提示: 按 Ctrl+C 退出 QEMU"
echo ""
make run

echo ""
echo "✓ 运行完成"
