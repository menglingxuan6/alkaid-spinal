package alkaid

import spinal.core._
import spinal.lib._

// 发送链路：字节两两成对，跨时钟送到发送域，再经线路编码输出20位发送字。
case class LinkTx() extends Component {
  import AlkaidConfig._

  val io = new Bundle {
    val bytes   = slave(Stream(FrameByte()))
    val txClk   = in Bool()
    val txReset = in Bool()
    val words   = master(Stream(Bits(20 bits)))
  }
  noIoPrefix()

  val framePairs = GroupCount * ChannelsPerGroup + 3
  val pairDepth  = 128

  val txClock = ClockDomain(
    io.txClk,
    io.txReset,
    config = ClockDomainConfig(resetKind = SYNC, resetActiveLevel = HIGH)
  )

  val pairs = new StreamFifoCC(FrameBytePair(), pairDepth, clockDomain, txClock,
    withPopBufferedReset = false)
  val firstByte     = Reg(Bits(8 bits)) init 0
  val haveFirstByte = RegInit(False)

  io.bytes.ready := !haveFirstByte || pairs.io.push.ready
  pairs.io.push.valid := haveFirstByte && io.bytes.valid
  pairs.io.push.payload.data := firstByte ## io.bytes.payload.data
  pairs.io.push.payload.last := io.bytes.payload.last

  when(io.bytes.fire) {
    when(!haveFirstByte) {
      firstByte := io.bytes.payload.data
    }
    haveFirstByte := !haveFirstByte
  }

  val tx = new ClockingArea(txClock) {
    val encoder      = new LineEncoder()
    val sendingFrame = RegInit(False)
    val secondByte   = RegInit(False)
    val pair         = pairs.io.pop

    encoder.io.bytes.valid := !sendingFrame || pair.valid
    encoder.io.bytes.payload.data := B"8'hBC"
    encoder.io.bytes.payload.isK := !sendingFrame
    when(sendingFrame) {
      encoder.io.bytes.payload.data := Mux(secondByte,
        pair.payload.data(7 downto 0), pair.payload.data(15 downto 8))
    }
    pair.ready := sendingFrame && secondByte && encoder.io.bytes.ready

    when(encoder.io.bytes.fire) {
      secondByte := !secondByte
      when(secondByte) {
        when(sendingFrame) {
          when(pair.payload.last) {
            sendingFrame := False
          }
        } elsewhen (pairs.io.popOccupancy >= framePairs) {
          sendingFrame := True
        }
      }
    }

    val firstSymbol  = Reg(Bits(10 bits)) init 0
    val secondSymbol = RegInit(False)
    val symbols      = encoder.io.symbols

    symbols.ready := !secondSymbol || io.words.ready
    io.words.valid := secondSymbol && symbols.valid
    io.words.payload := firstSymbol ## symbols.payload

    when(symbols.fire) {
      when(!secondSymbol) {
        firstSymbol := symbols.payload
      }
      secondSymbol := !secondSymbol
    }
  }
}
