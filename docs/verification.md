# 验证记录

## 新坐标格式与跨行退格（2026-12-15，通过）

用户要求“Backspace回到上一行时，回到上一行字符的右边，不用回到一行的最右边，坐标的格式改一下(x,y)的形式”。固件增加有界数字二元组解析；串口主格式为1起始列、行`(x,y)`，无需Esc或回车，保留旧ANSI兼容。行首Backspace/DEL扫描软件镜像的上一行可见内容，先移到最后非空格字符之后并保留该字符，再按一次正常删除。空行回行首；80列满行无可表示的右侧格时退到末格并擦除。详见interfaces.md。

验证：新增tb_xy_backspace.c检查短行、空行、尾随空格、满行、稀疏坐标写入与滚屏后的实际行尾；检查合法/带空格/越界/零坐标、普通括号文字、不完整候选、候选内退格、有界缓冲及ANSI兼容。主机undefined/bounds sanitizer运行通过。辅助脚本全部改用新格式，六组相同串口激励检查通过。真实CPU系统仿真新增跨行退格保留C、第二次删除C、新格式定位及像素域光标位置检查；完整默认build_sim.sh返回0，日志results/simulation_xy_backspace_2026-12-15.txt。

新固件RV32I text=2182、bss=2466字节。Gowin重新构建并核对STA setup/recovery、hold/removal违例均为0；使用既有基础时钟与专用光标CDC约束，未更改RTL。位流已成功下载SRAM，工具返回0、DONE；Flash未写。旧光标位流备份于build/archive/charflow_nano_before_xy_2026-12-15.fs。

| 实板项目 | 用户现场反馈 | 结论 |
|---|---|---|
| `(x,y)`定位 | 对`(1,5)TARGET:(10,5)`回复“符合，只有TARGET:和右侧闪烁光标” | 通过；命令本身不显示，右括号即生效 |
| 行首退格回上一行实际行尾 | “LINE-END完整，光标紧跟D后，符合” | 通过；未跳到第80列，末字符未删 |
| 返回行尾后再退格 | “LINE-EN，光标在N后，符合” | 通过；第二次按键正常删除D |

本次用户先退出占用串口的终端后才发送测试，使用DTR/RTS为低的if01接口。当前板上保留新版本及测试文字；屏幕结论来自用户现场观察，未伪造图像或自动回读。下载日志、发送字节和逐项反馈见results/xy_backspace_test_2026-12-15.json及xy_*.json；构建日志build_xy_backspace_2026-12-15.txt，当前版本指纹见build_manifest_xy_backspace_2026-12-15.json。此前实板记录中的ANSI写法属于当时测试版本。

## 可见闪烁光标（2026-12-15，构建/下载/实板确认通过）

用户要求增加可见闪烁光标、跟随输入和坐标命令移动并下载测试。新增CURSOR_INDEX/CTRL寄存器、固件位置发布、14位快照CDC握手和底部两行下划线叠加；默认亮/灭各0.5秒，位置变化后重新亮起。原字符RAM内容不变，彩条路径不叠加光标。

自动检查：

- tb_apb_text覆盖新寄存器复位、读写、2399边界、32位越界拒绝、控制位掩码和无意外字符写。
- tb_cursor_cdc检查双时钟快照原子传送、忙时保持、连续更新合并、最新状态收敛及共同复位恢复。事件仿真不模拟真实亚稳态，安全性依赖所记录的握手结构和约束。
- tb_cursor_overlay检查下划线几何、相邻字符格、消隐、使能、缩短参数下精确半周期计数及移动后亮起。
- tb_cursor_video逐像素核对完整帧，验证下划线与同步RAM/ROM的两拍元数据及消隐对齐。
- tb_terminal_cursor.c检查输入、ANSI定位、越界保持、CR/LF、行尾换行、退格跨行和滚屏后的位置发布；既有终端/扩展测试仍通过。
- tb_system由真实VexRiscv执行新固件，检查启动、UART输入和ANSI定位后的像素域光标状态；原字形像素检查仍通过。
- 完整默认build_sim.sh返回0，日志results/simulation_cursor_2026-12-15.txt。固件RV32I text=1486、bss=2430字节，未额外启用GOWIN_SIMLIB重新运行厂商模型。

构建与STA：初次普通相邻边沿分析报告光标CDC快照/同步器入口15个setup、1个hold违例。根据握手保证，仅对request/ack第一级同步器D端设置false-path；快照保持总线设置30ns最大、0ns最小延迟，其余同步器级间、HDMI和逻辑路径保持检查。另发现本机Gowin只激活最后一个SDC，故Tcl将基础时钟和CDC约束合并到单个构建SDC。最终报告核对clk27和四条CDC约束均Actived，setup/recovery及hold/removal违例均为0。报告build/fpga，构建日志results/build_cursor_2026-12-15.txt；不是通过切断整个时钟域来取得通过。

下载：`openFPGALoader -b tangnano20k -m build/fpga/charflow_nano.fs`返回0、DONE，加载100%。仅写SRAM，Flash未改写；旧无光标位流备份于build/archive/charflow_nano_before_cursor_2026-12-15.fs。

| 实板项目 | 用户现场反馈 | 结论 |
|---|---|---|
| 启动后的下划线闪烁 | 对“两行MEMBER下面第3行左侧短下划线约半秒亮/灭”回答“有” | 通过，非仪器精确周期测量 |
| 输入/退格后跟随 | “显示ABD，光标在D后闪烁，符合” | 通过 |
| 坐标命令移动，无后续打印字符 | “已移到TARGET右侧并闪烁，符合” | 通过，第5行第10列 |
| 删除和CRLF后换行 | “X保留、Y被擦除，光标在下一行行首闪烁，符合” | 通过，第6行第1列 |

结构化记录：results/cursor_test_2026-12-15.json；逐步发送字节及原始反馈：cursor_input/coordinate/newline_2026-12-15.json；下载日志：cursor_sram_2026-12-15.txt。屏幕观察来自用户，未生成照片或伪造自动测量。现运行带光标的正常终端，测试文字保留；断电后仍须重新下载SRAM。原2026-12-10位流清单属于历史版本，最新指纹见results/build_manifest_cursor_2026-12-15.json。

## 扩展功能实板测试完成（2026-12-15）

用户要求“继续”，从2026-12-14因断电中断的Backspace/DEL及滚屏恢复，不重复已确认项目。USB JTAG检测到Gowin GW2A(R)-18(C)，正常位流SHA-256仍与2026-12-10测试清单一致。重新下载正常位流至SRAM，工具返回0、DONE；等待启动后使用板载if01串口继续，Flash未写。

| 扩展项目 | 实板结论 | 日期及确认依据 |
|---|---|---|
| 串口坐标定位、越界保持光标 | 通过 | 12-14，COORD-A/BOUND!?对齐，COORD-B偏右，越界指令未移动标点。 |
| 行尾自动换行 | 通过 | 12-14，借助行号和横线确认ABC在行尾、DE在紧邻下一行行首。 |
| CR回车 | 通过 | 12-14，同一行显示XYCDE。 |
| LF及CRLF | 通过 | 12-14，ABC/DEF/GHI的三行位置及缩进均符合。 |
| Backspace（0x08）及DEL（0x7f） | 通过 | 12-15，测试移到标题第4行、结果第5/6行，加BS08/DEL7F标注。用户回复“其他都符合，[5] BACKSPACE / DEL在两行MEMBER文字下面隔一行”；空白第3行是预期，两行ABX无残留D。 |
| 末行换行触发滚屏 | 通过 | 12-15，用户回复“底部四行和顶部上移都符合”：末四行SCROLL-A/B/C/D，顶部MEMBER 1消失、MEMBER 2上移为第一行。 |
| 更高分辨率/外部DDR3 | 按用户要求排除 | 未实施本次测试，不标记通过。 |

本轮只调整退格测试的显示位置和标注，未修改RTL或固件，未重建位流。调整后的六组串口激励经sim/test_extension_vectors.py检查均通过；再次运行完整默认build_sim.sh返回0，日志见results/simulation_extensions_2026-12-15.txt。此次未额外启用GOWIN_SIMLIB；既有厂商原语结果仍以2026-12-10记录为准。

结构化汇总：results/extensions_test_2026-12-15.json；下载日志：results/extensions_resume_sram_2026-12-15.txt；现场原始反馈和发送字节：results/extension_backspace_visible_2026-12-15.json、results/extension_scroll_2026-12-15.json。显示结论来自用户现场观察，未冒充自动图像识别、实板照片、精确计时或吞吐量测量。滚屏使用分块延时发送，未测试持续满速输入下的无丢字性能。

当前板上保持正常终端测试画面，仅存在于SRAM；Flash断电启动、真实成员身份配置和显示器模式/频率实测仍不属于本次通过结论。

## 扩展功能逐项验证（2026-12-14）

根据作业原文，暂不验证高分辨率/外部DDR3。新增 `sim/tb_extensions.c`，以独立屏幕数组接收固件写入，分别检查串口坐标命令及越界、行尾换行、CR回行首、Backspace擦除及替换、30行内容向上滚动与末行清空。`./scripts/build_sim.sh` 本次返回0，五项均通过；这是主机固件测试，坐标命令通过 `terminal_feed` 输入，不代表物理串口实测。既有系统仿真还覆盖了真实CPU串口坐标命令及可见像素。

前期系统识别板载调试器 `/dev/ttyUSB1`，向其发送 `ESC[5;10HCOORD` 的写操作返回成功，当时显示结果待确认。后续逐项现场结果见下节。串口写成功不等于屏幕验收通过；滚屏期间可能出现FIFO溢出，须按实际发送速率和观察结果评估。

### 本轮逐项现场记录（2026-12-14，因实验室断电暂停）

scripts/test_extensions.py按coordinate、wrap、cr、lf、backspace、scroll依次发送，SENT仅表示字节已发送。新增sim/test_extension_vectors.py用相同六组字节流检查真实C终端实现的独立预期字符单元，六项均通过；完整默认回归也通过，日志为results/simulation_extensions_2026-12-14.txt。已有其他扩展测试文件和记录保留，不据此推断屏幕实测通过。

首轮发送后用户报告显示器黄灯、无画面，坐标结果无法观察。重新加载正常SRAM位流后用户确认“先有彩条，后有文字”，未写Flash。重试串口打开前将DTR/RTS设低；最初无画面的具体原因未定位，不将其归因于控制线。

| 项目 | 本次实板结果 | 观察证据 |
|---|---|---|
| 坐标定位/越界保护 | 通过 | 用户确认COORD-A与BOUND!?对齐，COORD-B偏右，越界命令未改变后续标点位置。 |
| 自动换行 | 通过 | 初次无法判断行号；按用户要求增加ROW07～ROW11、CENTER09/CENTER10和横线后，用户确认“是，两行紧挨，ABC和DE位置符合”。 |
| CR回车 | 通过 | 用户确认“显示XYCDE，符合”，即覆盖同一行开头、保留其余字符。 |
| LF/CRLF | 通过 | 用户确认“三行及缩进都符合”，LF保留列、CRLF回到行首。 |
| Backspace/DEL | 已发送，未确认 | 两行ABCD退两格再写X的数据已成功发送，随后用户说明“实验室断电了，今天先到这里”；不判通过或失败。 |
| 滚屏 | 尚未实板测试 | 因用户要求停止，未发送scroll测试。主机测试通过不替代实板结果。 |

已停止所有设备操作。下次需重新加载正常终端位流到SRAM，恢复HDMI后从Backspace/DEL继续，再测滚屏；不需要重复已确认项目，除非出现新的回归问题。Flash未改写。原始异常、恢复、发送字节和用户观察见results/extensions_test_2026-12-14.json和extension_*.json。

自动换行测试的行标记及横线只改变测试激励，调整后再次运行sim/test_extension_vectors.py，六项仍通过；未修改RTL或固件，未重新生成或改写正常位流。

## 成员占位文字实板测试（2026-12-14，通过）

在持续彩条通过后，用户要求“测试成员文字”。核对正常终端位流SHA-256与2026-12-10测试清单一致，成员配置、main及正常顶层也与已测源码一致。无需修改源码或重新构建。

`openFPGALoader -b tangnano20k -m build/fpga/charflow_nano.fs`返回0，SRAM加载100%，输出DONE；未改写Flash。正常终端位流替换了之前的持续彩条诊断位流。日志见results/member_text_sram_2026-12-14.txt。

要求用户等待至少5秒并观察两行`MEMBER 1: SET NAME AND ID`、`MEMBER 2: SET NAME AND ID`后，用户明确回复“两行文字都正常显示”。据此判定当前实板上的CPU/固件初始化、字符缓存、字模渲染与HDMI成员占位文字输出链路通过。该结论依据用户现场观察，不是自动图像识别或实板照片。

当前开发板保持正常终端工程运行，可继续测试串口。真实成员姓名/学号尚未配置，彩条持续时间未用计时工具测量，串口输入及Flash断电启动本次未测。结构化记录见results/member_text_test_2026-12-14.json。

## 持续彩条实板测试（2026-12-14，通过）

用户要求“先完成播放彩带的测试”。新增独立持续彩条诊断顶层，复用现有PLL/复位、视频时序、彩条和HDMI发送器。正常终端工程未改为持续彩条。

- 自动回归：`CROSS_COMPILE=/opt/xpack-riscv-none-elf-gcc-13.3.0-2/bin/riscv-none-elf- ./scripts/build_sim.sh`返回0。新增tb_colorbars_top逐像素检查完整800×525帧的三路TMDS解码颜色、消隐控制符与帧回绕。记录见results/simulation_2026-12-14.txt；本轮未额外启用GOWIN_SIMLIB，既有厂商原语测试记录仍归属于2026-12-10。
- FPGA构建：`python3 scripts/build_fpga.py --colorbars`返回0，综合、PnR及位流生成完成，STA setup/recovery和hold/removal违例端点均为0。报告在build/colorbars。
- USB检测：沙箱内libusb初始化失败，获得USB访问后检测到Gowin GW2A(R)-18(C)，IDCODE 0x81b。
- 实际下载：`openFPGALoader -b tangnano20k -m build/colorbars/charflow_nano.fs`返回0，加载100%，输出DONE。仅写SRAM，未写Flash；日志见results/colorbars_sram_2026-12-14.txt。
- 实际观察：用户回复“有稳定彩带，从左到右分别是白黄青绿粉红蓝黑”。与预期白、黄、青、绿、紫红、红、蓝、黑一致；记录为用户现场观察，未生成或冒充实板照片。

结论：当前连接的Nano 20K和显示器已通过持续彩条显示测试。尚未测量实际像素时钟、读取显示器640×480/60Hz模式信息、验证正常工程的5秒切换、字符/串口或断电Flash启动；不能把本次结果扩展为这些项目通过。当前开发板保持持续彩条测试版，断电后SRAM配置丢失。结构化记录见results/colorbars_test_2026-12-14.json。

## 当前结论（2026-12-10）

计划中的基础RTL、固件、工具和集成模块已有实际实现。可移植模块/系统仿真、固件构建和本机Gowin原语测试通过；候选Tang Nano 20K工程已完成综合、布局布线及位流生成，当前约束下的STA setup/recovery和hold/removal违例端点均为0。实板尚未烧录或验证，不能将此结论用于声明课程或硬件验收通过。

## 可重复执行

本机执行的环境配置：

```sh
export CROSS_COMPILE=/opt/xpack-riscv-none-elf-gcc-13.3.0-2/bin/riscv-none-elf-
export GOWIN_SIMLIB=/home/jrt/dev-tools/gowin-education/IDE/simlib/gw2a/prim_sim.v
./scripts/build_sim.sh
python3 scripts/build_fpga.py
```

工具：Icarus Verilog 11.0、xPack GCC 13.3.0、主机C编译器、Python 3.10.12、Gowin Education V1.9.9.03。固件使用`-march=rv32i -mabi=ilp32`，链接脚本预留2 KiB栈。当前ELF text=1350、data=0、bss=2430字节（包含2400字节终端镜像），RAM容量32768字节。

## 测试范围

| 测试 | 结果与覆盖 |
|---|---|
| tb_video | PASS：800×525整帧逐像素计数、同步脉宽/极性、消隐、八色彩条、缩短参数计时和复位。默认5秒的真实时间仍待板测。 |
| tb_apb_text | PASS：设置阶段无写入、合法末单元写、完整32位越界索引、不支持操作和非法地址。 |
| tb_uart、tb_uart_protocol | PASS：字节接收、错误停止位、FIFO边界/溢出/同时读写，短起始毛刺、背靠背帧及±2%位周期。系统测试使用缩放的时钟/波特率周期比以缩短仿真。 |
| tb_apb_uart | PASS：空/非空数据读取、状态位、W1C与非法访问。 |
| tb_tmds | PASS：四控制符、1024个数据编码/解码往返，独立计算输出符号运行差分并检查界限及内部累积一致。非完整DVI协议一致性套件。 |
| tb_text_renderer | PASS：2400单元经独立写时钟填入、同步RAM/字体ROM、完整帧逐像素参考、字符边界、消隐、同步和模式延迟对齐。 |
| tb_bus、tb_decode | PASS：Wishbone/APB设置和访问阶段、等待保持、一次完成、错误及部分MMIO访问拒绝，地址译码与未映射错误。 |
| tb_boot_ram | PASS：指令/数据读取、字节掩码写和范围错误。 |
| tb_reset、tb_clock | PASS：复位异步置位/两沿同步释放、功能时钟模型的频率和锁定启动。 |
| tb_serializer | PASS：变化字流的DDR位序、连续符号和差分互补；还单独在真实Gowin原语模型上执行。 |
| tb_hdmi | PASS：RGB三通道映射、四种HS/VS控制编码与颜色解码，包括一直为0的颜色输入。 |
| tb_system | PASS：真实VexRiscv执行当前固件、清屏及两行占位信息，串口Hi、ANSI坐标写入和字符RAM对应可见像素；623848个系统时钟周期完成。此测试按默认占位信息断言，修改成员配置后应相应调整启动文字期望。 |
| tb_terminal.c | PASS：主机C检查清屏、坐标边界、退格、CR/LF、行尾换行、滚屏、普通`[`及合法/越界ANSI坐标。 |
| test_tools.py | PASS：3项Python测试检查小端转换、零填充、容量错误和ASCII字体。串口脚本dry-run通过；没有实际串口设备测试。 |
| tb_gowin_ram | PASS：本机DPB模型对全部8192初始化字逐字核对，并检查4个bank的双端口和字节写。 |
| 厂商tb_clock | PASS：本机rPLL/CLKDIV模型检查25.2 MHz像素时钟、126 MHz串行时钟、锁定/复位启动。 |
| 顶层构建 | PASS：CHARFLOW_SIM下板级顶层展开；Gowin对硬件分支实际综合、PnR和生成位流。 |

最终仿真输出保存于`results/simulation_2026-12-10.txt`。Gowin原语测试依赖本机库，不随项目分发。没有执行形式验证、全RISC-V ISA测试、完整后仿真、模拟电气仿真或独立协议认证。

## 综合、时序与产物

候选器件为GW2AR-LV18QN88C8/I7，使用来自已固定版本Sipeed参考的Nano约束。`build/fpga`保留本次.fs位流、PnR报告、完整HTML时序报告、build.log和timing_summary.json；`results/fpga_summary_2026-12-10.txt`提取真实报告的摘要。构建脚本遇到工具失败或时序违例会返回非零。

STA识别系统27 MHz、串行126 MHz、像素25.2 MHz。不能只凭Fmax或生成位流判断通过；本次同时检查setup/recovery和hold/removal端点统计。没有为绕过违例增加宽泛false-path例外。

已知工具诊断：上游最小CPU保留未使用的RVC/mtvec_mode内部信号，Gowin提示无驱动；译码模块被优化展开；I_clk_d存在generic clock routing提示。沙箱中的Gowin不能写用户缓存sh.log，但工程本地报告及位流成功生成。上述提示保留在build.log，不能代替实板时钟质量和硬件核对。

## 尚待真实验收

- 用户已确认Tang Nano系列，按前文Nano 20K工程推进；仍需核对实板容量标识、PCB版本及课程许可。Primer 20K不能使用当前Nano管脚约束。
- 姓名/学号替换及学生对主要设计的人工审查。
- 下载器与USB权限、烧录、板上PLL锁定、视频电气信号和显示器DVI兼容性。
- 实际5秒计时、640×480/60Hz模式信息、字符外观、连续串口、长时间稳定性、溢出恢复、所有编辑及坐标命令的板测照片/记录。
- RAM跨域同地址更新可能撕裂，设计不保证原子帧。FIFO满时丢新数据是设计行为，需在板测中确认状态和恢复。
- 更高分辨率扩展未实现/验证；不是当前基础模块完成结论的一部分。

这些项没有用仿真结果或照片占位冒充完成。学生须按原作业要求记录人工设计、理解、验收和实验过程。

## 2026-12-15：Pos回车交互定位

当前固件以Pos + Enter进入坐标编辑；HDMI英文提示为Please enter coordinates (x,y):，Backspace/DEL修改，最后Enter提交，普通模式的(x,y)作为文字显示。历史即时坐标测试属于旧版本。

- 自动回归：`CROSS_COMPILE=/opt/xpack-riscv-none-elf-gcc-13.3.0-2/bin/riscv-none-elf- ./scripts/build_sim.sh`退出0，见results/simulation_pos_2026-12-15.txt。覆盖Pos提示与命令编辑、大小写、可见BS/DEL编辑、右括号不提前提交、CR/LF/CRLF确认、范围/空白/未完成输入重试、32字节边界、提示保护、字面括号、原有退格/滚屏及ANSI兼容；真实CPU端到端通过（623881周期）。
- 独立C边界检查：undefined/bounds sanitizer通过，见results/pos_sanitizer_2026-12-15.txt。
- FPGA：Gowin构建退出0；最终STA setup/recovery=0、hold/removal=0，见results/build_pos_2026-12-15.txt、build/fpga/timing_summary.json。时钟/CDC约束在最终报告中为Actived。固件text=2571字节、bss=2481字节。源码/产物哈希见results/build_manifest_pos_2026-12-15.json。
- SRAM：openFPGALoader退出0，Done/DONE，见results/download_pos_2026-12-15.txt；未写Flash。串口已发送Pos提示阶段，发送成功不等于显示通过。实板观察状态见results/pos_test_2026-12-15.json；尚未确认的编辑和跳转不得认定为通过。

待人工审查：学生理解状态及真实课程验收；Flash启动、串口压力/溢出恢复仍未在本轮验证；DDR3/高分辨率按用户要求排除。

Pos实板观察补充：用户确认英文提示正常（原话“是，不过还有一行TARGET”，TARGET为测试参考标记）；随后确认候选已从(10,4)退格改为(10,5)，光标仍在右括号后、未提前跳转（原话“是的”）。已发送一次CRLF提交，最终目标位置待用户观察；分阶段发送及原始反馈见results/pos_test_2026-12-15.json。

Pos实板提交确认：用户回复“是的”，确认一次Enter后光标从坐标编辑处移到第5行第10列、TARGET:右侧，未额外换行。至此英文提示、Backspace/DEL修改且提交前不跳转、Enter确认定位三个已测交互阶段均通过。非法坐标重试及缓冲边界只经自动测试，本轮未进行这些项的人工实板观察。

## 2026-12-15：用户提供的成员信息

config.h现为JIA RONGTIAN 2454311、WU XUHUI 2450967。完整默认回归退出0，真实CPU测试逐字核对两行全部字符及尾部空白（623881周期）；见results/simulation_members_2026-12-15.txt。Gowin构建退出0，setup/recovery与hold/removal违例均0，见results/build_members_2026-12-15.txt；源码/产物哈希见results/build_manifest_members_2026-12-15.json。已临时下载SRAM，退出0、Done/DONE，见results/download_members_2026-12-15.txt；未写Flash。新姓名学号实板显示尚待用户观察，状态记录于results/members_test_2026-12-15.json。已有占位文字实板通过属于历史版本，不替代新文字确认。

成员信息实板确认：用户回复“yes”，确认彩条结束后两行完整显示JIA RONGTIAN 2454311和WU XUHUI 2450967。仅确认文字内容和可见显示，不外推精确5秒测量或Flash启动。

## 2026-12-15：Pos定位成功后清除后缀

用户明确选择Pos定位成功后自动清除新位置到屏幕末尾。实现从目标格起（含该格）逐格清空显示RAM和软件镜像，光标留在目标；前缀保持，无效坐标不触发清除，ANSI定位仍仅移动。独立主机测试及undefined/bounds检查通过，见results/pos_clear_sanitizer_2026-12-15.txt；覆盖完整前缀/后缀、提交前不清除、首末边界、错误坐标及后续滚屏一致性。完整默认回归状态以results/simulation_pos_clear_2026-12-15.txt最终退出结果为准，未完成前不标记通过。

Gowin构建退出0；最终setup/recovery=0、hold/removal=0，见results/build_pos_clear_2026-12-15.txt与results/build_manifest_pos_clear_2026-12-15.json。实板下载和观察尚未完成，后续记录results/pos_clear_test_2026-12-15.json。串口无完成回传，自动脚本在提交后等待150ms再发正文；不据此宣称无限连续输入或压力测试通过。

Pos清除后续检查：完整默认回归退出0，真实CPU端到端检查通过（1211881周期），包括末行哨兵提交前保留、提交后164..2399单元全空、目标前Hi保留、输入Z及可见字形。新位流已成功下载SRAM，openFPGALoader退出0、Done/DONE，见results/download_pos_clear_2026-12-15.txt；未写Flash。已发送多行清除测试激励，待用户观察第6行仅剩KEEP|、光标紧随其后及下面所有行空白；发送成功不等于画面通过。

Pos清除实板确认：用户回复“是的”，确认第6行仅保留KEEP|、光标紧随其后，右侧及下方至末行的测试文字全部消失，上方姓名学号与Pos提示保留。该场景实板通过；首末格/非法输入/软件镜像后续滚屏边界为自动验证，未额外宣称对应实板通过。
