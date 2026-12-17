# CharFlow

RISC-V UART字符终端控制器：上电5秒彩条，随后显示可配置成员信息，并接收ASCII字符。已实现并集成计划中的RTL、固件与工具模块，包含换行、回车、退格、滚屏和坐标命令。用户已确认使用Tang Nano系列，结合前文按Tang Nano 20K工程推进；具体PCB版本仍需核对。2026-12-14～15已成功下载SRAM，并由用户现场确认彩条、成员占位文字及串口坐标/换行/回车/退格/滚屏；高分辨率/DDR3按要求排除。Flash断电启动尚待实测，姓名学号已按用户提供内容配置并经实板显示确认，课程改板许可尚未记录。原作业限定Tang Primer 20K，不能将当前Nano约束直接用于Primer。

## 构建与测试

依赖Icarus Verilog、主机C编译器、Python 3、GNU Make，以及支持RV32I/ILP32的RISC-V GCC。工具路径通过环境变量配置：

```sh
export CROSS_COMPILE=/opt/xpack-riscv-none-elf-gcc-13.3.0-2/bin/riscv-none-elf-
make check
```

在其他电脑将CROSS_COMPILE改为本机工具链前缀；默认是PATH中的riscv-none-elf-。测试入口会先构建固件，再运行模块、软件和真实CPU端到端仿真。测试失败返回非零。可选使用本机Gowin原语库测试串行器、RAM和PLL：

```sh
export GOWIN_SIMLIB=/home/jrt/dev-tools/gowin-education/IDE/simlib/gw2a/prim_sim.v
make check
```

上述绝对路径是当前电脑示例，不写入构建脚本。普通仿真不需要Gowin库或Scala；固定版本CPU RTL已保留许可证。

## 候选Nano 20K构建

确认板卡与constraints中的参考版本一致后，使用本机合法安装的Gowin Education：

```sh
export GW_SH=gw_sh
make fpga
```

脚本在临时ASCII路径运行Gowin，避免旧工具无法处理中文项目路径；结果保存至build/fpga。脚本检查时序报告中的setup/recovery及hold/removal违例，存在违例时失败；生成位流本身不能代表通过验收。最新结果见docs/verification.md。不会自动烧录开发板。

firmware/build包含ELF、map、反汇编、二进制、8192字32位小端readmemh文件和由固件生成的Gowin DPB初始化封装。`make clean`移除构建产物。原始Gowin临时工程和厂商库不提交。

## 使用

### 可见闪烁光标

正常终端工程已加入白色下划线光标，覆盖当前字符格底部两行，默认亮0.5秒、灭0.5秒；输入、退格、换行和合法坐标命令都会更新位置，移动后重新亮起。启动文字显示后，光标位于第3行第1列；彩条阶段隐藏，不改写字符内容。2026-12-15已下载SRAM并由用户逐项确认闪烁、输入/退格、坐标命令无后续字符时移动及CRLF换行行为。

串口终端输入`Pos`并按Enter，HDMI显示`Please enter coordinates (x,y):`；再输入例如`(10,5)`，可用Backspace/DEL修改，最后按Enter才移动到第5行第10列，并清空从该格到屏幕末尾的字符。随后输入的字符从该位置写入。x是列、y是行，从1开始；坐标错误时显示英文错误并重新提示。详见docs/interfaces.md；旧版交互的历史实板记录仍保留。

### 持续彩条实板测试

2026-12-14已完成SRAM下载，用户确认HDMI显示稳定的白、黄、青、绿、粉（紫红）、红、蓝、黑彩条。此为独立诊断工程，持续显示，不包含CPU/串口或5秒切换；正常终端工程仍保留原行为。

```sh
python3 scripts/build_fpga.py --colorbars
openFPGALoader -b tangnano20k -m build/colorbars/charflow_nano.fs
```

该构建不需要固件工具链。临时SRAM下载断电失效，不改写Flash。测试证据见results/colorbars_test_2026-12-14.json和docs/verification.md。

firmware/include/config.h已配置用户提供的两行成员信息：`JIA RONGTIAN 2454311`、`WU XUHUI 2450967`；修改后需重新构建固件和FPGA。默认115200 baud、8N1、无流控。串口发送脚本依赖pyserial：

```sh
python3 scripts/serial_test.py /dev/ttyUSB0 --row 3 --col 4 --text 'Hello CharFlow'
python3 scripts/serial_test.py unused --dry-run --text 'ASCII check'
```

字符会写入当前单元后向右移动；支持CR、LF、退格、自动换行与滚屏。行首按Backspace/DEL会返回上一行最后一个非空格字符后面，不立即删除该行末字符；再按一次才删除。空行回到行首；上一行80列全满时退到第80格并擦除该格。

新定位流程为`Pos` → Enter → `(x,y)` → Enter，例如`Pos`回车后输入`(4,3)`再回车，在第3行第4列开始显示后续字符。范围x=1–80、y=1–30，支持退格编辑和CR/LF/CRLF确认；未提交前光标停留在编辑位置；提交成功后自动清空新光标所在格至屏幕末尾，保留该位置之前的内容。提示显示在HDMI；当前串口没有回传，因此PC终端的本地回显不等同于HDMI编辑。普通模式直接输入`(x,y)`只显示文字。脚本`--col/--row`自动发送新流程；旧ANSI定位仍兼容。脚本只记录发送行为，屏幕结果需人工观察。

逐项扩展测试使用`scripts/test_extensions.py`。在正常终端位流运行且HDMI画面正常时，按`coordinate`、`wrap`、`cr`、`lf`、`backspace`、`scroll`的顺序一次运行一项；每项核对屏幕后再继续，滚屏最后执行。例如：

```sh
python3 scripts/test_extensions.py --port /dev/ttyUSB1 --case coordinate --log results/coordinate.json
```

串口设备以本机枚举为准；脚本打开前将DTR/RTS设低，分块发送并留出滚屏处理时间。日志的SENT只表示字节已发送，不能代替屏幕通过结论。`sim/test_extension_vectors.py`用完全相同的字节流检查C终端的独立预期字符单元，并由默认回归入口执行。此测试流程不包含DDR3或更高分辨率。

2026-12-14现场确认坐标/越界保护、自动换行、CR、LF/CRLF通过后因实验室断电暂停；2026-12-15恢复SRAM并完成Backspace/DEL与滚屏实板确认。至此上述扩展项目均通过，DDR3/更高分辨率未测试。详细记录及发送字节、用户原始反馈见docs/verification.md和results/extensions_test_2026-12-15.json。

## 设计与验收资料

- docs/interfaces.md：地址、时钟、RAM延迟和终端语义。
- docs/architecture.md：实际架构、时钟计算和跨域边界。
- docs/verification.md：已执行检查、证据与未验证项。
- docs/third_party.md：CPU、字体、厂商参考的固定版本及许可。
- docs/development_log.md、docs/ai_usage_log.md：开发、排错、AI生成和待人工验收记录。

原作业要求学生完成主要设计工作并记录GenAI使用。这里保留的是可审查的生成实现和自动验证证据，学生人工审查、课程许可和实板实验结果仍需由小组真实补充。更高分辨率扩展未实现或宣称通过。
