package alkaid

import spinal.core._
import spinal.lib._

// 数字读出组合：帧缓存加组帧器
case class DigitalReadout() extends Component {
  val io = new Bundle {
    val start = slave(Event)
    val abort = in Bool()

    val captureActive = out Bool()
    val captureError  = out Bool()
    val buffersFull   = out Bool()

    val groups = Vec(slave(Stream(AdcSample())), AlkaidConfig.GroupCount)
    val bytes  = master(Stream(FrameByte()))
  }
  noIoPrefix()

  val frameStore = new FrameStore()
  val framer     = new PacketFramer()

  io.start >> frameStore.io.start
  frameStore.io.abort := io.abort
  io.captureActive := frameStore.io.captureActive
  io.captureError  := frameStore.io.captureError
  io.buffersFull   := frameStore.io.bothFull

  for (group <- 0 until AlkaidConfig.GroupCount) {
    io.groups(group) >> frameStore.io.groups(group)
  }

  frameStore.io.sample >> framer.io.sample
  framer.io.bytes >> io.bytes
}
