package alkaid

import spinal.core._

// CRC-16/CCITT-FALSE 的按字节组合更新函数。
// 多项式 0x1021、初值 0xFFFF、MSB first、最终异或 0x0000。
// update 接收当前 CRC 和一个待计算的字节，返回处理该字节后的 CRC。
// CRC 寄存器以及每帧何时复位由 PacketFramer 管理。
object Crc16 {
  def update(data: Bits, crc: Bits): Bits = {
    // 在 Scala 展开硬件时检查参数位宽，避免错误的端口宽度进入 CRC 电路。
    require(data.getWidth == 8, "Crc16.update expects one byte")
    require(crc.getWidth == 16, "Crc16.update expects a 16-bit CRC")

    // 从传入的 CRC 开始计算。Scala 的 for 循环展开为八级组合逻辑。
    // 一次调用即可计算完整字节的 CRC，无需等待八个时钟周期。
    var next = crc
    for (bit <- 7 downto 0) {
      // 反馈位由当前 CRC 的最高位与输入数据的当前比特异或得到。
      val feedback = next(15) ^ data(bit)
      // CRC 左移一位，最低位补 0。
      val shifted  = next(14 downto 0) ## False
      // 反馈位为 1 时与生成多项式 0x1021 异或，为 0 时仅使用移位结果。
      // 每一级的结果作为下一比特计算的输入。
      next = shifted.asBits ^ Mux(feedback, B"16'h1021", B(0, 16 bits))
    }
    // 返回第 8 级组合逻辑的结果，供调用方在字节握手完成后写入 CRC 寄存器。
    next
  }
}
