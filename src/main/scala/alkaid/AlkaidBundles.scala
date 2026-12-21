package alkaid

import spinal.core._

// Bundle 将属于同一笔传输的多个硬件信号组合在一起。
// 下面定义的是各模块间的数据载荷类型，Stream 或 Flow 在模块接口处附加握手信号。

// SPI命令解析出的内部寄存器访问请求
case class ConfigRequest() extends Bundle {
  // True 为写操作，False 为读操作。
  val write   = Bool()
  // 8 位寄存器地址，16 位写入数据。
  val address = UInt(8 bits)
  val data    = Bits(16 bits)
}

// 寄存器访问响应
case class ConfigResponse() extends Bundle {
  // 16 位读数据和错误标记；本类型定义访问响应的数据结构。
  val data  = Bits(16 bits)
  val error = Bool()
}

// 采集控制交给帧缓存的单个样本
case class AdcSample() extends Bundle {
  // 组号由所在的接口决定，channel 表示该组内的通道号。
  val channel = UInt(AlkaidConfig.ChannelWidth bits)
  // ADC 原始转换结果和采集时对应的增益状态。
  val adc     = Bits(AlkaidConfig.AdcWidth bits)
  val gain    = Bool()
}

// 帧缓存交给组帧器的16位样本
case class FrameSample() extends Bundle {
  // ADC、增益和填充位已经拼接成 16 位数据。
  val data = Bits(AlkaidConfig.WordWidth bits)
  // last 仅标记本帧最后一个样本（第 120 个）。
  val last = Bool()
}

// 组帧器交给发送链路的字节
case class FrameByte() extends Bundle {
  val data = Bits(8 bits)
  // last 仅标记整帧最后一个字节，也就是 CRC 的低字节。
  val last = Bool()
}

// 发送链路内部的16位数据对
case class FrameBytePair() extends Bundle {
  // 第一个字节位于高 8 位，第二个字节位于低 8 位。
  val data = Bits(16 bits)
  // 第二个字节是帧末字节时，last 为 True。
  val last = Bool()
}

// 线路编码输入：一个字节加一个“是否为控制码”标记
case class LineByte() extends Bundle {
  val data = Bits(8 bits)
  // True 表示 K 控制码，False 表示 D 数据码。
  val isK  = Bool()
}
