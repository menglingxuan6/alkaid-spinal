# ALKAID SpinalHDL 工程骨架

本目录是 ALKAID 120 通道数字芯片的 SpinalHDL 工程。工程按照
“顶层定义接口，再逐层实现子模块”的方式组织。

## 模块结构

- `AlkaidChipTop`：完整数字芯片顶层，连接 SPI 配置通路和高速数据通路
- `SpiTransport`：模式 0、8 位、高位先发的 SPI 物理层
- `SpiConfigProtocol`：4 字节 SPI 命令解析器
- `ConfigRegisters`：影子配置、活动配置、状态和软触发
- `Acquisition`：采集主状态机
- `FrameStore`：十组双缓存
- `PacketFramer`：帧头、样本、帧尾和循环冗余校验序列
- `Crc16`：循环冗余校验，当前只保留接口
- `LineEncoder`：线路编码，当前为直通占位
- `LinkTx`：跨时钟缓存和 20 位发送字
- `Serializer20`：20 位发送字串行化

## 编译

```bash
sbt -batch compile
```

## 生成 Verilog

```bash
sbt -batch 'runMain alkaid.AlkaidMain'
```

生成结果位于 `rtl/`，每个子模块单独一个 Verilog 文件，
顶层为 `AlkaidChipTop.v`。

## 当前占位部分

- `Crc16` 目前固定输出 0，后续实现多项式 0x1021、初值 0xFFFF
  的按字节更新。
- `LineEncoder` 目前把 8 位数据补零透传，后续替换为 8b/10b 编码。
- `SpiConfigProtocol` 的返回字节入队先按事务开始预装，后续需要与
  `SpiTransport` 的逐拍时序对齐。
- `AlkaidChipTop` 中的 `Serializer20` 实例尚未接入位时钟域，
  等待低压差分信号宏确定后再连接。
