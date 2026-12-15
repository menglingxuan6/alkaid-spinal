package alkaid

import spinal.core._

// CRC-16/CCITT-FALSE 的按字节组合更新函数。
// 多项式 0x1021、初值 0xFFFF、MSB first、最终异或 0x0000。
object Crc16 {
  def update(data: Bits, crc: Bits): Bits = {
    require(data.getWidth == 8, "Crc16.update expects one byte")
    require(crc.getWidth == 16, "Crc16.update expects a 16-bit CRC")

    var next = crc
    for (bit <- 7 downto 0) {
      val feedback = next(15) ^ data(bit)
      val shifted  = next(14 downto 0) ## False
      next = shifted.asBits ^ Mux(feedback, B"16'h1021", B(0, 16 bits))
    }
    next
  }
}
