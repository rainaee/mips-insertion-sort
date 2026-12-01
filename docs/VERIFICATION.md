# 验证与复现

## 本地已执行

- Vivado 2023.2 xvlog/xelab/xsim：两组测试 PASS。
- Vivado 综合（xc7a35tcpg236-1）：完成，无错误/关键警告，无锁存器。
- 历史证据保存在 evidence/，日志中的绝对路径和机器名保持原样，是当次执行环境；不是当前 checkout 的路径。

| 测试 | 覆盖 |
| --- | --- |
| fixed_tb | -128/127、混合正负、零、重复值、逆序、单元素、空输入、256 容量和第 257 次输入、短抖动、长按不重复、LED、左右浏览首尾、十进制四位段码与负号 |
| units_tb | slt 正/负溢出边界、立即数译码、默认 20 ms 去抖、不同按键独立稳定判定 |

fixed_tb 将去抖和扫描缩至 8 个周期，用于逻辑验证。units_tb 使用真实默认 1,000,000 周期去抖门限。固定向量测试不等于所有数据的穷尽证明；没有布线后仿真或真实板卡测试。

## Windows / Vivado

在仓库根目录：

```powershell
python assemble.py
.\run_tests.ps1 -VivadoBin 'C:/Xilinx/Vivado/2023.2/bin'
```

更改安装位置后传入实际 bin。run_tests.ps1 的不带参数默认路径保留原开发机位置，可显式覆盖。

编译生成的日志在 sim/，脚本要求两个日志均有 PASS 且进程返回成功。失败时先查看 *_elaborate.log 和 *_test.log。

## Linux / CI

README 中的 Icarus 命令与 .github/workflows/simulation.yml 一致。CI 还检查重新汇编后的 memfile.dat 和 sort.lst 是否与提交版本一致。CI 通过不替代 Vivado 综合或上板验证。

## 综合

```powershell
vivado -mode batch -source synth.tcl
```

综合估计资源：2865 LUT、350 FF、0 latch。原综合 WNS +8.776 ns；缺少实际板卡引脚及 I/O 延时约束，不可据此宣称板级时序通过。修改代码后应重新综合，不应复用旧 evidence 作为新版本结果。

## 原故障复现

baseline/ 保留原始 HDL 和 memfile.dat；review_tb.v 为后续新增测试平台，不属于原始用户文件。编译 baseline/rtl/*.v 与 baseline/review_tb.v，以 baseline 为工作目录运行；不加 load 保留原路径故障，加 testplusarg load 在测试平台补加载本地 memfile，复现误录入和等待松键死循环。原始 HDL 的绝对路径刻意保留用于对照。
