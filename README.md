# picorv32-rv32-env

PicoRV32 的 **RV32 固件编译环境**（仅编译，不含仿真器），离线打包、免 sudo、免系统安装。

## 内容

| 文件 | 说明 |
|---|---|
| `setup.sh` | `source` 后加载临时环境（只改 `PATH` 和 `MAKEFLAGS`） |
| `env/picorv32-compile-env.tar.gz` | 裁剪版 xPack RISC-V GCC 15.2.0（`rv32i`/`rv32im`/`rv32imc`，含 `libgcc`），解压后约 208 MB |
| `install.sh` | 校验并解压工具链 |
| `SHA256SUMS` | 压缩包校验和 |

## 用法

```bash
# 1. 放到 picorv32 仓库根目录（与 Makefile 同级）
# 2. 校验并解压
./install.sh

# 3. 加载环境并编译固件
source setup.sh
make firmware/firmware.hex
```

解压后可直接 `make firmware/firmware.hex`；`make test` 需要 iverilog，本包**不含**仿真器。

## 迁移说明

- 工具链通过 `RPATH=$ORIGIN/../../..` 定位自带库，整个目录可任意搬移。
- 要求目标机：x86_64 Linux，glibc >= 2.27。
- 退出环境：`picorv32_deactivate`。

## 限制

- 只适用于 `-nostdlib` 的 firmware/tests 编译；不含 newlib、gdb、g++、Fortran、LTO。
- 需要仿真（iverilog/verilator）或 picosoc 时，请使用完整环境（约 4 GB）。
