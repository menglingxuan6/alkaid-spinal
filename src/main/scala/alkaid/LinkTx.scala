package alkaid

import spinal.core._
import spinal.lib._

// 发送链路：将组帧器的字节两两拼成 16 位数据对，通过异步 FIFO 跨时钟传输，
// 再在发送域逐字节进行 8b/10b 编码，将两个 10 位符号拼成 20 位发送字。
// 无完整帧发送时，持续产生 K28.5 空闲码。
case class LinkTx() extends Component {
  import AlkaidConfig._

  // 一、输入字节流、发送时钟复位和 20 位输出字流。
  val io = new Bundle {
    val bytes   = slave(Stream(FrameByte()))
    val txClk   = in Bool()
    val txReset = in Bool()
    val words   = master(Stream(Bits(20 bits)))
  }
  noIoPrefix()

  // 二、帧长度和跨时钟 FIFO 配置
  // 120 个样本各占一对字节，帧头、帧尾和 CRC 各占一对，总计 123 个 16 位数据对。
  val framePairs = GroupCount * ChannelsPerGroup + 3
  // FIFO 容量为 128 对，能够存放至少一整帧 123 对数据。
  val pairDepth  = 128

  // 定义发送时钟域，使用独立的发送时钟和高有效同步复位。
  val txClock = ClockDomain(
    io.txClk,
    io.txReset,
    config = ClockDomainConfig(resetKind = SYNC, resetActiveLevel = HIGH)
  )

  // 跨时钟 FIFO：写端位于当前系统时钟域，读端位于 txClock 发送时钟域。
  val pairs = new StreamFifoCC(FrameBytePair(), pairDepth, clockDomain, txClock,
    withPopBufferedReset = false)
  // 三、系统时钟域的字节成对逻辑：暂存第一字节，等待第二字节。
  val firstByte     = Reg(Bits(8 bits)) init 0
  val haveFirstByte = RegInit(False)

  // 尚无第一字节时可直接暂存；已有第一字节时，需等待 FIFO 有空间才接收第二字节。
  io.bytes.ready := !haveFirstByte || pairs.io.push.ready
  // 第二字节有效时才提出 FIFO 写请求，按先高后低的顺序拼成 16 位数据对。
  pairs.io.push.valid := haveFirstByte && io.bytes.valid
  pairs.io.push.payload.data := firstByte ## io.bytes.payload.data
  pairs.io.push.payload.last := io.bytes.payload.last

  // 每次字节握手后在第一、第二字节之间切换，只有第一字节需要寄存器暂存。
  when(io.bytes.fire) {
    when(!haveFirstByte) {
      firstByte := io.bytes.payload.data
    }
    haveFirstByte := !haveFirstByte
  }

  // 四、发送时钟域：空闲/数据选择和逐字节编码。
  // ClockingArea 内的寄存器与编码器使用发送时钟，而非系统时钟。
  val tx = new ClockingArea(txClock) {
    val encoder      = new LineEncoder()
    // sendingFrame 表示正在发送数据帧；secondByte 表示当前数据对的第二字节。
    val sendingFrame = RegInit(False)
    val secondByte   = RegInit(False)
    val pair         = pairs.io.pop

    // 空闲期间持续向编码器输入 K28.5（0xBC，isK=True）。
    // 数据帧期间使用 FIFO 数据，isK=False，包括普通帧头字节 0xBC。
    encoder.io.bytes.valid := !sendingFrame || pair.valid
    encoder.io.bytes.payload.data := B"8'hBC"
    encoder.io.bytes.payload.isK := !sendingFrame
    when(sendingFrame) {
      // 先编码 FIFO 数据对的高字节，再编码低字节。
      encoder.io.bytes.payload.data := Mux(secondByte,
        pair.payload.data(7 downto 0), pair.payload.data(15 downto 8))
    }
    // 数据对只有在第二字节被编码器接收后才完成 FIFO 读出握手，避免重复或丢失字节。
    pair.ready := sendingFrame && secondByte && encoder.io.bytes.ready

    // 五、在每个数据对/空闲符号对的边界切换发送状态。
    // 必须等发送端 FIFO 已保存至少 123 对数据，才从空闲切换到数据发送。
    // 因此不会在尚未准备好一整帧时就开始发送帧头。
    when(encoder.io.bytes.fire) {
      secondByte := !secondByte
      when(secondByte) {
        when(sendingFrame) {
          when(pair.payload.last) {
            // 数据帧末尾的数据对完成后恢复发送 K28.5 空闲符号。
            sendingFrame := False
          }
        } elsewhen (pairs.io.popOccupancy >= framePairs) {
          sendingFrame := True
        }
      }
    }

    // 六、将两个编码结果拼接成 20 位并行发送字。
    // 第一符号先暂存，第二符号有效时与第一符号拼接。
    val firstSymbol  = Reg(Bits(10 bits)) init 0
    val secondSymbol = RegInit(False)
    val symbols      = encoder.io.symbols

    // 第一个符号可先接收；接收第二个符号需要下游串行器准备好一个完整 20 位字。
    symbols.ready := !secondSymbol || io.words.ready
    io.words.valid := secondSymbol && symbols.valid
    // 第一个符号在 bit[19:10]、第二个符号在 bit[9:0]，串行器将按最高位先发。
    io.words.payload := firstSymbol ## symbols.payload

    // 编码输出握手成功后推进符号位置；下游暂停时保持暂存符号和拼接状态。
    when(symbols.fire) {
      when(!secondSymbol) {
        firstSymbol := symbols.payload
      }
      secondSymbol := !secondSymbol
    }
  }
}
