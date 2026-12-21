package alkaid

import spinal.core._
import spinal.lib._

// 数字读出子系统：将十组 ADC 样本存入乒乓缓存，再通过组帧器转换为连续字节流。
case class DigitalReadout() extends Component {
  // 一、对采集控制和发送链路提供的接口
  val io = new Bundle {
    // start 用于预约写缓存，abort 取消当前尚未完成的采集。
    val start = slave(Event)
    val abort = in Bool()

    // 对外返回当前写帧状态、样本顺序错误以及双缓存占满状态。
    val captureActive = out Bool()
    val captureError  = out Bool()
    val buffersFull   = out Bool()

    // 十条独立的样本流输入；输出是一条带帧末标记的 8 位字节流。
    val groups = Vec(slave(Stream(AdcSample())), AlkaidConfig.GroupCount)
    val bytes  = master(Stream(FrameByte()))
  }
  noIoPrefix()

  // 二、例化两个实际硬件子模块
  val frameStore = new FrameStore()
  val framer     = new PacketFramer()

  // 三、连接帧缓存启动、取消和状态信号。
  // >> 自动连接 Stream/Event 的 valid、ready 以及有载荷时的 payload。
  io.start >> frameStore.io.start
  frameStore.io.abort := io.abort
  io.captureActive := frameStore.io.captureActive
  io.captureError  := frameStore.io.captureError
  io.buffersFull   := frameStore.io.bothFull

  // 在硬件展开时生成十组对应的连接，每组独立握手接收样本。
  for (group <- 0 until AlkaidConfig.GroupCount) {
    io.groups(group) >> frameStore.io.groups(group)
  }

  // 四、读出数据通路：16 位样本进入组帧器，组帧后的 8 位字节交给下游。
  // 下游暂停时 ready 将通过 Stream 握手向前传递。
  frameStore.io.sample >> framer.io.sample
  framer.io.bytes >> io.bytes
}
