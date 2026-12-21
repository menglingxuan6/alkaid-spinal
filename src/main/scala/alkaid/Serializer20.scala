package alkaid

import spinal.core._
import spinal.lib._

// 20 位发送字串行化器，每个字先发送最高位，每个时钟周期输出一位。
case class Serializer20() extends Component {
  // 一、输入输出接口
  val io = new Bundle {
    // 输入为两个 10 位编码符号组成的 20 位并行字，使用 Stream 握手接收。
    val words       = slave(Stream(Bits(20 bits)))
    // serialValid 表示当前比特有效，serialBit 为串行数据，endOfWord 标记每字最后一位。
    val serialValid = out Bool()
    val serialBit   = out Bool()
    val endOfWord   = out Bool()
  }
  noIoPrefix()

  // 二、并行装载移位寄存器和剩余比特计数器
  val shift     = Reg(Bits(20 bits)) init 0
  // 5 位计数器可以表示 0～20，空闲为 0，最后一位时为 1。
  val remaining = Reg(UInt(5 bits)) init 0
  val active    = remaining =/= 0
  val last      = remaining === 1

  // 三、输出信号与输入握手
  // 空闲或正在输出旧字最后一位时允许接收新字，以实现连续发送。
  io.words.ready := !active || last
  io.serialValid := active
  // 始终读取移位寄存器最高位，得到 MSB first 的位序。
  io.serialBit   := shift.msb
  io.endOfWord   := last

  // 四、并行装载和逐位发送
  // 握手成功时装载新字，计数器初始化为 20；装载优先于移位。
  when(io.words.fire) {
    shift     := io.words.payload
    remaining := 20
  } elsewhen (active) {
    // 每个活动时钟左移一位并补 0，同时剩余比特数减 1。
    // 计数到 0 后 serialValid 自动撤销，等待下一个发送字。
    shift := shift(18 downto 0) ## False
    remaining := remaining - 1
  }
}
