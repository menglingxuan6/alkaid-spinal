package alkaid

import spinal.core._
import spinal.lib._
//啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊
// 模式0的SPI从机，每个字节高位先发。
// 输入使用两级同步，字节状态使用系统时钟。
case class SpiTransport() extends Component {
  val io = new Bundle {
    val sclk = in Bool()
    val mosi = in Bool()
    val csN  = in Bool()

    val miso        = out Bool()
    val misoEnable  = out Bool()

    val rx           = master(Flow(Bits(8 bits)))
    val rxAccept     = in Bool()
    val rxOverflow   = out Bool()

    val tx           = slave(Stream(Bits(8 bits)))
    val txUnderflow  = out Bool()

    val selected          = out Bool()
    val transactionStart  = out Bool()
    val transactionEnd    = out Bool()
    val partialByte       = out Bool()
  }
  noIoPrefix()

  val sclkSync = BufferCC(io.sclk, False)
  val mosiSync = BufferCC(io.mosi, False)
  val csSync   = BufferCC(io.csN, True)

  val previousSclk = RegNext(sclkSync) init False
  val previousCsN  = RegNext(csSync) init True

  val start   = previousCsN && !csSync
  val end     = !previousCsN && csSync
  val sample  = !csSync && !start && sclkSync && !previousSclk
  val falling = !csSync && !sclkSync && previousSclk

  val bitIndex    = Reg(UInt(3 bits)) init 0
  val rxShift     = Reg(Bits(8 bits)) init 0
  val txShift     = Reg(Bits(8 bits)) init 0
  val txAvailable = RegInit(False)
  val finishingByte = RegInit(False)

  val firstBit = sample && bitIndex === 0
  val lastBit  = sample && bitIndex === 7
  val received = rxShift(6 downto 0) ## mosiSync

  io.selected         := !csSync
  io.transactionStart := start
  io.transactionEnd   := end
  io.partialByte      := end && bitIndex =/= 0

  // 未同步片选可以直接关断输出驱动，同步后的片选决定数据内容
  io.misoEnable := !csSync && !io.csN
  io.miso       := txShift.msb

  io.rx.valid     := lastBit && io.rxAccept
  io.rx.payload   := received
  io.rxOverflow   := lastBit && !io.rxAccept
  io.tx.ready     := firstBit && txAvailable
  io.txUnderflow  := firstBit && !txAvailable

  when(csSync) {
    bitIndex := 0
    finishingByte := False
  } otherwise {
    when(sample) {
      bitIndex := bitIndex + 1
      rxShift := received
      finishingByte := lastBit
    }
    when(falling) {
      finishingByte := False
    }
  }

  // 在字节的第一个采样沿之前读取下一发送字节，避免片选释放时多消耗字节
  when(start || (falling && finishingByte)) {
    txShift     := Mux(io.tx.valid, io.tx.payload, B(0, 8 bits))
    txAvailable := io.tx.valid
  } elsewhen (falling) {
    txShift := txShift(6 downto 0) ## False
  }
}
