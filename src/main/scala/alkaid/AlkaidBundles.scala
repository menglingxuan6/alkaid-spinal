package alkaid

import spinal.core._

// SPI命令解析出的内部寄存器访问请求
case class ConfigRequest() extends Bundle {
  val write   = Bool()
  val address = UInt(8 bits)
  val data    = Bits(16 bits)
}

// 寄存器访问响应
case class ConfigResponse() extends Bundle {
  val data  = Bits(16 bits)
  val error = Bool()
}

// 采集控制交给帧缓存的单个样本
case class AdcSample() extends Bundle {
  val channel = UInt(AlkaidConfig.ChannelWidth bits)
  val adc     = Bits(AlkaidConfig.AdcWidth bits)
  val gain    = Bool()
}

// 帧缓存交给组帧器的16位样本
case class FrameSample() extends Bundle {
  val data = Bits(AlkaidConfig.WordWidth bits)
  val last = Bool()
}

// 组帧器交给发送链路的字节
case class FrameByte() extends Bundle {
  val data = Bits(8 bits)
  val last = Bool()
}

// 发送链路内部的16位数据对
case class FrameBytePair() extends Bundle {
  val data = Bits(16 bits)
  val last = Bool()
}

// 线路编码输入：一个字节加一个“是否为控制码”标记
case class LineByte() extends Bundle {
  val data = Bits(8 bits)
  val isK  = Bool()
}
