#!/usr/bin/env bash
# =============================================================================
# PicoRV32 临时编译环境（仅本仓库，不修改系统环境）
#
#   source setup.sh          # 加载环境
#   picorv32_deactivate      # 退出环境
#
# 环境内容（全部位于本仓库 env/ 目录下，可整体迁移）：
#   env/xpack-riscv-none-elf-gcc-15.2.0-1/  RISC-V GCC（编译 firmware 必需）
#   env/oss-cad-suite/                      iverilog / vvp / verilator / yosys（可选）
#
# 只编译 firmware（没有仿真器也能用）：
#   make firmware/firmware.hex
# 完整仿真（需要 env/oss-cad-suite）：
#   make test
#
# 说明：Makefile 通过 $(TOOLCHAIN_PREFIX) 调用 gcc，这里用 MAKEFLAGS 传入
#       TOOLCHAIN_PREFIX，因此不需要改动仓库中任何受版本控制的文件。
# =============================================================================

if [ "${BASH_SOURCE[0]:-}" = "$0" ]; then
    echo "请用 source 方式加载:  source ${BASH_SOURCE[0]}" >&2
    return 1 2>/dev/null || exit 1
fi

_picorv32_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_picorv32_env="$_picorv32_root/env"
_picorv32_suite="$_picorv32_env/oss-cad-suite"

# ---- 定位 RISC-V 工具链（必需） ----------------------------------------------
_picorv32_prefix=""
for _d in "$_picorv32_env"/xpack-riscv-none-elf-gcc-*/; do
    if [ -x "${_d}bin/riscv-none-elf-gcc" ]; then
        _picorv32_prefix="${_d}bin/riscv-none-elf-"
        break
    fi
done

if [ -z "$_picorv32_prefix" ]; then
    echo "错误: 在 $_picorv32_env 下找不到 xpack-riscv-none-elf-gcc-*（编译 firmware 必需）" >&2
    unset _picorv32_root _picorv32_env _picorv32_suite _picorv32_prefix _d
    return 1
fi

# ---- 仿真器（可选） ----------------------------------------------------------
_picorv32_have_sim=0
if [ -x "$_picorv32_suite/bin/iverilog" ]; then
    _picorv32_have_sim=1
fi

# ---- 记录原始环境（只在首次加载时记录） -------------------------------------
if [ -z "${PICORV32_ENV_ACTIVE:-}" ]; then
    export PICORV32_ENV_OLD_PATH="$PATH"
    export PICORV32_ENV_OLD_MAKEFLAGS="${MAKEFLAGS-}"
    export PICORV32_ENV_ACTIVE=1
fi

# ---- PATH：有仿真器时把它的 bin 放到最前 -------------------------------------
if [ "$_picorv32_have_sim" = 1 ]; then
    case ":$PATH:" in
        *":$_picorv32_suite/bin:"*) ;;
        *) export PATH="$_picorv32_suite/bin:$PATH" ;;
    esac
fi

# ---- 让 make 使用本地 RISC-V 工具链 -------------------------------------------
# MAKEFLAGS 里的变量赋值等价于 make 命令行参数，优先级高于 Makefile 内的默认值。
export PICORV32_TOOLCHAIN_PREFIX="$_picorv32_prefix"
case " ${MAKEFLAGS-} " in
    *"TOOLCHAIN_PREFIX="*) ;;
    *) export MAKEFLAGS="TOOLCHAIN_PREFIX=$_picorv32_prefix ${MAKEFLAGS-}" ;;
esac

# ---- 退出环境 ----------------------------------------------------------------
picorv32_deactivate() {
    if [ -n "${PICORV32_ENV_ACTIVE:-}" ]; then
        export PATH="$PICORV32_ENV_OLD_PATH"
        if [ -n "${PICORV32_ENV_OLD_MAKEFLAGS:-}" ]; then
            export MAKEFLAGS="$PICORV32_ENV_OLD_MAKEFLAGS"
        else
            unset MAKEFLAGS
        fi
        unset PICORV32_ENV_OLD_PATH PICORV32_ENV_OLD_MAKEFLAGS \
              PICORV32_ENV_ACTIVE PICORV32_TOOLCHAIN_PREFIX
        hash -r 2>/dev/null
        unset -f picorv32_deactivate
        echo "PicoRV32 环境已退出。"
    fi
}

# ---- 状态输出 ----------------------------------------------------------------
echo "PicoRV32 环境已加载（临时环境，位于 $_picorv32_root/env）"
printf '  %-10s %s\n' "riscv-gcc" "$("${_picorv32_prefix}gcc" --version 2>&1 | head -1)"
echo "  工具链前缀: $_picorv32_prefix"
if [ "$_picorv32_have_sim" = 1 ]; then
    printf '  %-10s %s\n' "iverilog"  "$(iverilog -V 2>&1 | head -1)"
    printf '  %-10s %s\n' "verilator" "$(verilator --version 2>&1 | head -1)"
    echo "  编译 firmware: make firmware/firmware.hex    完整仿真: make test"
else
    echo "  仿真器: 未安装（仅编译模式，make test 不可用）"
    echo "  编译 firmware: make firmware/firmware.hex"
fi
echo "  退出环境: picorv32_deactivate"

unset _picorv32_root _picorv32_env _picorv32_suite _picorv32_prefix _picorv32_have_sim _d
