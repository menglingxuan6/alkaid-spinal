# ALKAID SpinalHDL 数字工程

本目录是 ALKAID 120 通道数字芯片（10 组 × 12 通道）的 SpinalHDL 工程。
设计包含 SPI 配置、采集控制、十组乒乓缓存、246 字节组帧、CRC16、
8b/10b 线路编码、跨时钟缓存和 20 位串行发送。

## 模块结构

- `AlkaidChipTop`：数字顶层，连接配置、采集、读出和串行发送链路
- `SpiTransport`：模式 0、8 位、高位先发的 SPI 物理层
- `SpiConfigProtocol`：固定 4 字节全双工 SPI 帧；同帧返回同步字、状态和读数据
- `ConfigRegisters`：影子配置、活动配置、状态、提交和软触发
- `Acquisition`：清理、空闲、模拟复位、积分、稳定、转换请求、结果接收七状态机
- `FrameStore`：十组通道各自的双缓存，读写乒乓切换
- `PacketFramer`：帧头、120 个高字节/低字节样本、帧尾、CRC 高低字节，共 246 字节
- `Crc16`：CRC-16/CCITT-FALSE，多项式 `0x1021`，初值 `0xFFFF`，MSB first
- `LineEncoder`：完整数据码 8b/10b 编码；控制码当前实现协议所需的 K28.5（`0xBC`）
- `LinkTx`：字节成对、异步 FIFO 跨到 `txClk`、空闲时发送 K28.5
- `Serializer20`：每字 20 位、MSB 先发，输出位由 `txClk` 驱动

## SPI 配置协议

固定 4 字节、模式 0、片选低有效、每字节高位先发：

| 字节 | 主机发送 | 芯片同帧返回 |
|---|---|---|
| 0 | `{R/W,7'b0}`，1 读 / 0 写 | `0xA5` 同步字 |
| 1 | 8 位寄存器地址 | 事务开始时的状态字节 |
| 2 | 写数据高 8 位；读时填 0 | 读数据高 8 位；写时返回 0 |
| 3 | 写数据低 8 位；读时填 0 | 读数据低 8 位；写时返回 0 |

状态字节：`b0` 采集忙、`b1` 超时、`b2` 采集错误、`b3` 访问或 SPI 协议错误、
`b4` 软件触发等待、`b5` 缓存满，`b7..b6` 保留。

片选结束时检查帧长、字节完整性和命令保留位。格式错误的帧被丢弃，
访问错误、传输错误和格式错误共用 b3，写 0x01 的 bit3 清除。
0x02 写 1 提交配置，采集忙时拒绝并置 b3。空闲提交优先于同时到达的触发。
外部触发源应保持 valid 到 ready 握手，成功提交后的下一拍可接收触发。

## 发送帧格式

```text
BC BC | 120 × (样本高8位, 样本低8位) | 3C 3C | CRC高8位 CRC低8位
```

- 每个缓存样本 16 位：`12位ADC | 1位增益 | 3位填充0`。
- CRC 覆盖前 244 字节（帧头、240 字节样本和帧尾），最后附加 CRC 高、低字节。
- 链路空闲发送交替 RD 的 K28.5；帧数据按 8b/10b 编码后每 2 个 10 位符号组成 1 个 20 位发送字。
- 顶层 `serialBit`、`serialValid`、`endOfWord` 位于 `txClk` 域，`txClk` 即 FPGA 逻辑版本的位时钟。
- 这一版输出的是 FPGA 可实现的单端串行逻辑；具体 OSERDES/ODDR、LVDS 差分驱动、引脚和时序约束需按实际 FPGA 板卡补充。

## 编译、生成与验证

依赖：sbt/Scala、Verilator、Yosys、Python 3（标准库）。

```bash
make compile   # 编译 SpinalHDL
make gen       # 重新生成 rtl/*.v
make lint      # Verilator 静态检查
make synth     # Yosys 层次/组合/综合前检查
make test      # 运行 11 个 RTL 自检查仿真
make generic   # 通用逻辑综合，网表和统计见 build/generic.v、build/generic.log
make gate      # 在通用网表上复跑顶层串行用例（零延迟）
make formal    # 用 Yosys SAT 做串行器 44 拍有界检查
make verify    # 对现有 rtl 运行 lint、synth、test、gate、formal
make dc-check  # 检查上级 DC 脚本、工艺库及工具依赖
make dc        # 使用上级工程的 DC 流程和实际数字顶层
make clean     # 清理仿真 build/
```

生成文件为 `rtl/*.v`，顶层是 `AlkaidChipTop.v`。Vivado 读取生成后的
Verilog；修改 Scala 后应先执行 `make gen`，不要手改生成的 `.v`。

`make test` 覆盖：

1. `LineEncoder` 的 K28.5、RD+/RD−、D.x.0/D.x.7 等 8b/10b 已知向量；
2. `PacketFramer` 的 246 字节顺序、尾标志和 CRC-16/CCITT-FALSE；
3. 顶层全双工 SPI 写/读、影子提交、状态清除、访问错误、软件触发与偏置使能；
4. `LinkTx + Serializer20` 的异步 FIFO、K28.5 空闲、246 符号和 MSB-first 位序；
5. 顶层非零 ADC/增益数据经采集、缓存、组帧、CRC、8b/10b 到串行位流的端到端比对。
6. `tb_encoder_sweep` 检查全部 512 个数据码/RD 组合、暂停保持及后续 RD；
7. `tb_spi_edges` 检查 5 种 SCLK、8 种相位、故障帧、地址权限和提交同拍触发；
8. `tb_spi_transport` 检查物理层溢出、欠载、残缺字节和片选内恢复；
9. `tb_acquisition` 检查采集时序、超时、取消、异常恢复、错峰 ADC 与下游暂停；
10. `tb_frame_store` 检查乱序、取消、满缓存、并行读写和随机暂停；
11. `tb_stream` 在 60 MHz 系统时钟和 512 MHz 串行位时钟下校验 128 帧定时触发和
    128 帧持续请求，输出 `build/frame_timing.csv`。ADC 模型在转换握手后额外等待
    0～7 拍，数据种子 0xA11D，延迟序列初值 0xACE1。

在 Vivado 中单独运行新增测试时，先在工程根目录运行 `python3 sim/reference.py`。
将 `build/codes.hex`、`build/adc.hex`、`build/stream.hex` 及原有
`sim/expected_frame_symbols.hex` 按上述相对路径放到仿真工作目录。
两域同步复位须共同清空 FIFO，各自覆盖本域上升沿后可以错开释放。
运行中单侧复位会破坏 FIFO 指针对应关系，复位前的在途数据应丢弃。

DC 入口依赖上级目录的 `script/`、`Makefile`、`tool-dc.mk` 及库配置。
`asic/alkaid.sdc` 仅声明候选双时钟。可通过 `ALKAID_INTERFACE_SDC` 引入工艺和接口团队
确认的 I/O、跨域与时钟约束。实际工艺角及 SRAM 型号应按交付的库调整。
