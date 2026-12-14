package alkaid

import spinal.core._
import spinal.lib._

// 每组12通道的双缓存。写缓存完成一帧后切换，读缓存最后一个样本交出后释放。
case class FrameStore() extends Component {
  import AlkaidConfig._

  val io = new Bundle {
    val start = slave(Event)
    val abort = in Bool()

    val captureActive = out Bool()
    val captureError  = out Bool()
    val bothFull      = out Bool()

    val groups = Vec(slave(Stream(AdcSample())), GroupCount)
    val sample = master(Stream(FrameSample()))
  }
  noIoPrefix()

  val full      = Vec(Reg(Bool()) init False, 2)
  val writeBank = Reg(Bool()) init False
  val readBank  = Reg(Bool()) init False
  val capturing = Reg(Bool()) init False
  val expectedChannels = Vec(Reg(UInt(log2Up(ChannelsPerGroup + 1) bits)) init 0, GroupCount)

  io.start.ready     := !capturing && !full(writeBank.asUInt) && !io.abort
  io.captureActive   := capturing
  io.bothFull        := full(0) && full(1)

  val accepted = Bits(GroupCount bits)
  val invalid  = Bits(GroupCount bits)
  val done     = Bits(GroupCount bits)

  for (group <- 0 until GroupCount) {
    val input    = io.groups(group)
    val expected = expectedChannels(group)

    // ChannelsPerGroup作为该组完成的哨兵值
    input.ready := capturing && !io.abort && expected =/= ChannelsPerGroup
    accepted(group) := input.fire
    invalid(group)  := input.fire && input.payload.channel =/= expected
    done(group)     := expected === ChannelsPerGroup ||
      (accepted(group) && expected === ChannelsPerGroup - 1)

    when(io.start.fire) {
      expected := 0
    } elsewhen (accepted(group) && !invalid(group)) {
      expected := expected + 1
    }
  }

  val captureComplete = capturing && done.andR && !invalid.orR && !io.abort
  io.captureError := RegNext(invalid.orR) init False

  when(io.start.fire) {
    capturing := True
  } elsewhen (io.abort || invalid.orR || captureComplete) {
    capturing := False
  }
  when(captureComplete) {
    writeBank := !writeBank
  }

  val readGroup   = Reg(UInt(GroupWidth bits)) init 0
  val readChannel = Reg(UInt(ChannelWidth bits)) init 0
  val sampleValid = Reg(Bool()) init False
  val sampleLast  = Reg(Bool()) init False
  val sampleGroup = Reg(UInt(GroupWidth bits)) init 0

  val canRead    = !sampleValid || io.sample.ready
  val issueRead  = full(readBank.asUInt) && canRead && !(sampleValid && sampleLast)
  val endOfRow   = readGroup === GroupCount - 1
  val endOfFrame = endOfRow && readChannel === ChannelsPerGroup - 1
  val releaseBank = io.sample.fire && sampleLast

  when(canRead) {
    sampleValid := issueRead
  }
  when(issueRead) {
    sampleLast := endOfFrame
    sampleGroup := readGroup
    when(endOfRow) {
      readGroup := 0
      when(endOfFrame) {
        readChannel := 0
      } otherwise {
        readChannel := readChannel + 1
      }
    } otherwise {
      readGroup := readGroup + 1
    }
  }
  when(releaseBank) {
    readBank := !readBank
  }

  for (bank <- 0 until 2) {
    when(captureComplete && writeBank.asUInt === bank) {
      full(bank) := True
    } elsewhen (releaseBank && readBank.asUInt === bank) {
      full(bank) := False
    }
  }

  val addressWidth = log2Up(ChannelsPerGroup * 2)
  val readAddress  = readChannel.resize(addressWidth) +
    Mux(readBank, U(ChannelsPerGroup, addressWidth bits), U(0, addressWidth bits))
  val outputs = Vec(Bits(WordWidth bits), GroupCount)

  for (group <- 0 until GroupCount) {
    val samples = Mem(Bits(WordWidth bits), ChannelsPerGroup * 2)
    val writeAddress = expectedChannels(group).resize(addressWidth) +
      Mux(writeBank, U(ChannelsPerGroup, addressWidth bits), U(0, addressWidth bits))

    samples.write(
      writeAddress,
      io.groups(group).payload.adc ## io.groups(group).payload.gain ##
        B(0, SamplePaddingWidth bits),
      accepted(group) && !invalid(group)
    )
    outputs(group) := samples.readSync(readAddress, issueRead && readGroup === group)
  }

  io.sample.valid        := sampleValid
  io.sample.payload.data := outputs(sampleGroup)
  io.sample.payload.last := sampleLast
}
