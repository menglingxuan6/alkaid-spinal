package alkaid

import spinal.core._
import spinal.lib._

// SPI Mode 0 从机字节收发模块（CPOL=0，CPHA=0），每个字节 MSB first。
// SCLK 上升沿采样 MOSI，下降沿改变下一位 MISO；内部逻辑由系统时钟驱动。
// 输入先经两级同步，因此系统时钟必须足够快才能正确识别 SPI 的边沿和数据。
case class SpiTransport() extends Component {
  // 一、外部 SPI 引脚与内部字节流接口
  val io = new Bundle {
    val sclk = in Bool()
    val mosi = in Bool()
    val csN  = in Bool()

    // MISO 数据和输出驱动使能分开提供，便于外部 IO 实现片选高时的高阻状态。
    val miso        = out Bool()
    val misoEnable  = out Bool()

    // 接收端每收到一个完整字节产生 Flow，使用额外的 rxAccept 及溢出标记。
    val rx           = master(Flow(Bits(8 bits)))
    val rxAccept     = in Bool()
    val rxOverflow   = out Bool()

    // 发送端通过 Stream 获取返回字节，若没有准备好则报告发送缺数。
    val tx           = slave(Stream(Bits(8 bits)))
    val txUnderflow  = out Bool()

    // 给协议层的片选状态、帧开始/结束脉冲和残缺字节标志。
    val selected          = out Bool()
    val transactionStart  = out Bool()
    val transactionEnd    = out Bool()
    val partialByte       = out Bool()
  }
  noIoPrefix()

  // 二、输入跨时钟同步：BufferCC 将 SPI 异步引脚同步到系统时钟域。
  // SCLK 和 MOSI 的复位值为 0，低有效片选的复位值为 1（未选中）。
  val sclkSync = BufferCC(io.sclk, False)
  val mosiSync = BufferCC(io.mosi, False)
  val csSync   = BufferCC(io.csN, True)

  // 保存同步后的上一拍信号，与当前拍比较可检测边沿。
  val previousSclk = RegNext(sclkSync) init False
  val previousCsN  = RegNext(csSync) init True

  // 三、事务边界及 SPI 模式 0 的边沿检测
  // start/end 分别检测 CS 下降沿/上升沿；sample/falling 检测选中期间的 SCLK 边沿。
  val start   = previousCsN && !csSync
  val end     = !previousCsN && csSync
  val sample  = !csSync && !start && sclkSync && !previousSclk
  val falling = !csSync && !sclkSync && previousSclk

  // 四、位计数器和收发移位寄存器
  // bitIndex 用 3 位计数 0～7；第 8 个采样沿后自然回绕为 0。
  val bitIndex    = Reg(UInt(3 bits)) init 0
  val rxShift     = Reg(Bits(8 bits)) init 0
  val txShift     = Reg(Bits(8 bits)) init 0
  // txAvailable 记录已预装载的发送字节是否有效；finishingByte 记录刚完成末位采样。
  val txAvailable = RegInit(False)
  val finishingByte = RegInit(False)

  // 识别每字节第一个/最后一个采样沿，并计算 RX 左移后拼入当前 MOSI 的结果。
  val firstBit = sample && bitIndex === 0
  val lastBit  = sample && bitIndex === 7
  val received = rxShift(6 downto 0) ## mosiSync

  // 五、帧边界、MISO 和字节握手输出
  io.selected         := !csSync
  io.transactionStart := start
  io.transactionEnd   := end
  // CS 释放时位计数非 0，表示当前帧最后一个字节没有接满 8 位。
  io.partialByte      := end && bitIndex =/= 0

  // 未同步片选可以直接关断输出驱动，同步后的片选决定数据内容
  io.misoEnable := !csSync && !io.csN
  io.miso       := txShift.msb

  // 末位采样沿直接输出拼接完毕的字节；接收方拒绝时报告溢出。
  io.rx.valid     := lastBit && io.rxAccept
  io.rx.payload   := received
  io.rxOverflow   := lastBit && !io.rxAccept
  // 已预装载的发送字节在其第一个采样沿才完成 TX 握手。
  // 这样只预装载但未实际开始发送的字节，在片选释放时不会被额外消耗。
  io.tx.ready     := firstBit && txAvailable
  io.txUnderflow  := firstBit && !txAvailable

  // 六、接收路径：未选中时清空字节计数，选中后每个 SCLK 上升沿移入一位。
  when(csSync) {
    bitIndex := 0
    finishingByte := False
  } otherwise {
    when(sample) {
      bitIndex := bitIndex + 1
      rxShift := received
      finishingByte := lastBit
    }
    // 每个下降沿结束末位采样标志，供发送路径判断是否需要预装载下一字节。
    when(falling) {
      finishingByte := False
    }
  }

  // 七、发送路径：片选开始或上一字节末位后的下降沿预装载一个新字节。
  // 如果没有有效发送数据，则装入 0 并清除可用标志，首位采样时报告缺数。
  when(start || (falling && finishingByte)) {
    txShift     := Mux(io.tx.valid, io.tx.payload, B(0, 8 bits))
    txAvailable := io.tx.valid
  } elsewhen (falling) {
    // 字节内部的其他下降沿左移一位，使下一次上升沿前 MISO 已稳定为下一比特。
    txShift := txShift(6 downto 0) ## False
  }
}
