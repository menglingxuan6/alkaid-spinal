package alkaid

import spinal.core._

// 循环冗余校验模块，当前只保留接口。
// 正式实现使用多项式0x1021、初值0xFFFF、最终异或0x0000。
object Crc16 {
  def update(data: Bits, crc: Bits): Bits = {
    val next = Bits(16 bits)
    next := 0
    // TODO: 后续在这里实现按字节更新
    next
  }
}
