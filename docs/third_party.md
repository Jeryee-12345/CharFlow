# 第三方来源与固定版本

| 依赖 | 来源与固定版本 | 许可、配置、修改 |
|---|---|---|
| VexRiscv_Min.v | https://github.com/litex-hub/pythondata-cpu-vexriscv ，commit `642ecfed1c84460555d6d803d660cc60cfc1ecb6`，路径 `pythondata_cpu_vexriscv/verilog/VexRiscv_Min.v` | MIT，RTL 原样保留于 rtl/vendor/vexriscv；上游源项目 https://github.com/SpinalHDL/VexRiscv 。生成文件头标识 CPU git `8542a5786b26857f3ef830ae9e72eec031df42d3`、SpinalHDL v1.9.4。保留 LICENSE 和 GenCoreDefault.scala。 |
| CPU 配置 | 同一仓库 `verilog/Makefile` 的 VexRiscv_Min 目标 | `--iCacheSize 0 --dCacheSize 0 --mulDiv false --singleCycleShift false --singleCycleMulDiv false --bypass false --prediction none --outputFile VexRiscv_Min`。外部复位向量 0，RV32I/ILP32，无压缩指令，Wishbone 指令/数据端口，关闭中断输入。 |
| 字模 | https://github.com/dhepper/font8x8 ，commit `8e279d2d864e79128e96188a6b9526cfa3fbfef9` | Public Domain，原始 font8x8_basic.h 保留。转换脚本复制每行两次、反转位序，产生 8×16。详见 assets/font_LICENSE.txt。 |
| Nano 20K 参考 | https://github.com/sipeed/TangNano-20K-example ，commit `e23949a0a77381b94960cbc4e97a7c5e5ba8d222` | 查阅 hdmi/src/hdmi.cst、video_top.v、gowin_rpll/TMDS_rPLL.v、uart/src/top.cst，作为板级连接和原语参考。没有复制加密 DVI IP、专有生成文件或位流。 |
| Gowin 原语 | 本机 Gowin Education V1.9.9.03，gw2a/prim_sim.v | 原语库不随项目分发；设置 GOWIN_SIMLIB 使用本机合法安装。自写 rPLL、CLKDIV、OSER10、TLVDS_OBUF 和 DPB 封装，配置见 architecture.md。 |

Gowin 参考手册：官方 Clock User Guide https://cdn.gowinsemi.com.cn/UG286E.pdf ；本机 SUG949-1.6E HDL Coding、UG285 BSRAM、UG289 GPIO。参考资料不能替代实际板卡版本核对和电气实测。
