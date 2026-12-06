#!/usr/bin/env bash
# 校验并解压 picorv32 编译工具链
set -euo pipefail
cd "$(dirname "$0")"

if [ ! -f env/picorv32-compile-env.tar.gz ]; then
    echo "错误: 缺少 env/picorv32-compile-env.tar.gz" >&2
    exit 1
fi

echo "==> 校验 SHA256"
sha256sum -c SHA256SUMS

echo "==> 解压工具链"
tar -xzf env/picorv32-compile-env.tar.gz

echo
echo "完成。接下来："
echo "  source setup.sh"
echo "  make firmware/firmware.hex"
