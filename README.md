# MIPS 插入排序处理器

《处理器设计与实践》课程设计：在多周期 MIPS 风格 CPU 上执行 8 位有符号整数插入排序。

当前状态：**行为仿真通过，Vivado 综合通过；尚未上板。**

## 操作

1. 复位后，用 8 位拨码输入补码值（-128～127），LED 实时回显。
2. 中心键确认一个数，长按只录入一次，最多 256 个。
3. 右键结束输入并开始排序；空输入时忽略。
4. 自动显示最小值；右键下一项，左键上一项，首尾不越界。
5. 四位数码管按十进制显示，负数带负号；重新输入需复位。

`btn[0..4]` 分别为中、上、下、左、右，高有效。段线 `seg[0..6]=CA..CG`、`seg[7]=DP`，位选 `an[0]` 为个位，均低有效。实际引脚必须按板卡核对。

## 文件

| 路径 | 用途 |
| --- | --- |
| `rtl/` | 修复后的处理器、内存及外设 |
| `sort.asm` / `assemble.py` | 排序汇编源与标准库汇编器 |
| `memfile.dat` / `sort.lst` | 配套机器码与地址列表 |
| `sim/` | 两组自检测试平台 |
| `baseline/` | 用户原始 HDL、机器码和故障复现平台 |
| `evidence/` | 原始故障及修复后的验证证据 |
| [过程文档](docs/PROCESS.md) | 问题、修改及验证过程 |
| [交接文件](docs/HANDOFF.md) | 接手步骤、接口及待完成事项 |
| [验证说明](docs/VERIFICATION.md) | 覆盖范围与复现命令 |

## 运行

修改汇编后运行 `python assemble.py`。汇编器仅依赖 Python 标准库。

Windows + Vivado：

```powershell
.\run_tests.ps1 -VivadoBin 'C:/Xilinx/Vivado/2023.2/bin'
```

Linux + Icarus Verilog（与 CI 一致）：

```bash
python3 assemble.py
mkdir -p sim
iverilog -g2012 -s fixed_tb -o sim/fixed.vvp rtl/*.v sim/fixed_tb.v
(cd sim && vvp fixed.vvp)
iverilog -g2012 -s units_tb -o sim/units.vvp rtl/*.v sim/units_tb.v
(cd sim && vvp units.vvp)
```

综合：`vivado -mode batch -source synth.tcl`。脚本目标器件暂定为原代码注释所指 Basys3 的 `xc7a35tcpg236-1`；这不是实际板卡型号的确认。

## 边界

- 分支与跳转沿用原多周期 CPU 的**无延迟槽**语义；与附录手册完整 MIPS 的延迟槽定义不同，须在课程验收前确认。
- 排序在 CPU 上执行；十进制转换及动态扫描由内存映射外设执行，须确认课程允许这一分工。
- 未实现完整 MIPS ISA。旧机器码与修复版不能混用。
- 缺少实际板卡型号、引脚约束和板上验证；未生成可直接下载的 bitstream。
- 未附课程 PDF；原始代码来源和可用范围见 [来源说明](docs/PROVENANCE.md)。
