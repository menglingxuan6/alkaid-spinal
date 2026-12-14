package alkaid

import spinal.core._
import spinal.lib._

// 把帧缓存的120个16位样本转换成246字节帧：
// BC BC、240字节样本、3C 3C、循环冗余校验高低字节。
case class PacketFramer() extends Component {
  val io = new Bundle {
    val sample = slave(Stream(FrameSample()))
    val bytes  = master(Stream(FrameByte()))
  }
  noIoPrefix()

  object Phase extends SpinalEnum {
    val HeaderFirst, HeaderSecond, SampleHigh, SampleLow,
        TailFirst, TailSecond, CrcHigh, CrcLow = newElement()
  }

  val phase      = RegInit(Phase.HeaderFirst)
  val lowByte    = Reg(Bits(8 bits)) init 0
  val lastSample = Reg(Bool()) init False
  val crc        = Reg(Bits(16 bits)) init B"16'hFFFF"

  io.sample.ready := False
  io.bytes.valid := True
  io.bytes.payload.data := 0
  io.bytes.payload.last := phase === Phase.CrcLow

  switch(phase) {
    is(Phase.HeaderFirst) {
      io.bytes.payload.data := B"8'hBC"
      io.bytes.valid := io.sample.valid
      when(io.bytes.fire) {
        phase := Phase.HeaderSecond
      }
    }
    is(Phase.HeaderSecond) {
      io.bytes.payload.data := B"8'hBC"
      when(io.bytes.fire) {
        phase := Phase.SampleHigh
      }
    }
    is(Phase.SampleHigh) {
      io.bytes.payload.data := io.sample.payload.data(15 downto 8)
      io.bytes.valid := io.sample.valid
      io.sample.ready := io.bytes.ready
      when(io.sample.fire) {
        lowByte    := io.sample.payload.data(7 downto 0)
        lastSample := io.sample.payload.last
        phase      := Phase.SampleLow
      }
    }
    is(Phase.SampleLow) {
      io.bytes.payload.data := lowByte
      when(io.bytes.fire) {
        phase := Phase.SampleHigh
        when(lastSample) {
          phase := Phase.TailFirst
        }
      }
    }
    is(Phase.TailFirst) {
      io.bytes.payload.data := B"8'h3C"
      when(io.bytes.fire) {
        phase := Phase.TailSecond
      }
    }
    is(Phase.TailSecond) {
      io.bytes.payload.data := B"8'h3C"
      when(io.bytes.fire) {
        phase := Phase.CrcHigh
      }
    }
    is(Phase.CrcHigh) {
      io.bytes.payload.data := crc(15 downto 8)
      when(io.bytes.fire) {
        phase := Phase.CrcLow
      }
    }
    is(Phase.CrcLow) {
      io.bytes.payload.data := crc(7 downto 0)
      when(io.bytes.fire) {
        phase := Phase.HeaderFirst
      }
    }
  }

  when(io.bytes.fire) {
    when(phase === Phase.CrcLow) {
      crc := B"16'hFFFF"
    } elsewhen (phase =/= Phase.CrcHigh) {
      crc := Crc16.update(io.bytes.payload.data, crc)
    }
  }
}
