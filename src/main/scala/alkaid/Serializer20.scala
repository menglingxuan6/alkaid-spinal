package alkaid

import spinal.core._
import spinal.lib._

// 20位发送字串行化器，每个字先发送最高位
case class Serializer20() extends Component {
  val io = new Bundle {
    val words       = slave(Stream(Bits(20 bits)))
    val serialValid = out Bool()
    val serialBit   = out Bool()
    val endOfWord   = out Bool()
  }
  noIoPrefix()

  val shift     = Reg(Bits(20 bits)) init 0
  val remaining = Reg(UInt(5 bits)) init 0
  val active    = remaining =/= 0
  val last      = remaining === 1

  io.words.ready := !active || last
  io.serialValid := active
  io.serialBit   := shift.msb
  io.endOfWord   := last

  when(io.words.fire) {
    shift     := io.words.payload
    remaining := 20
  } elsewhen (active) {
    shift := shift(18 downto 0) ## False
    remaining := remaining - 1
  }
}
