package alkaid

import spinal.core._
import spinal.lib._

// ALKAID 完整数字芯片顶层，负责各硬件子模块的例化和接口连接。
// 控制通路：SPI 引脚 → 字节收发 → 命令解析 → 配置寄存器及采集控制。
// 数据通路：十组 ADC → 采集控制 → 乒乓缓存 → 组帧/CRC → 8b/10b → 串行输出。
// 系统时钟域负责配置、采集及组帧，发送时钟域负责线路编码和串行发送。
case class AlkaidChipTop() extends Component {
  import AlkaidConfig._

  // 一、芯片数字部分的外部端口
  val io = new Bundle {
    // SPI 引脚：时钟、MOSI、低有效片选、MISO 和 MISO 输出使能。
    val spiSclk = in Bool()
    val spiMosi = in Bool()
    val spiCsN  = in Bool()
    val spiMiso = out Bool()
    val spiMisoEnable = out Bool()

    // 发送时钟和高有效同步复位；默认系统 clk/reset 由 SpinalHDL 自动生成。
    val txClk   = in Bool()
    val txReset = in Bool()

    // 外部触发使用 Event 握手，外部控制器保持 valid 直到 ready；cancel 用于终止采集。
    val externalTrigger = slave(Event)
    val cancel          = in Bool()

    // 模拟前端的复位、积分、采样保持、通道号及 ADC 公共转换请求。
    val afeReset   = out Bool()
    val integrate  = out Bool()
    val sampleHold = out Bool()
    val scanChannel = out UInt(ChannelWidth bits)
    val convert    = master(Event)
    // 模拟或 ADC 适配器完成清理后返回 flushDone。
    val flushDone  = in Bool()
    // 十组的 12 位增益掩码、10 位全局偏置、各组 10 位偏置微调及偏置使能。
    val afeGainMasks = out Vec(Bits(ChannelsPerGroup bits), GroupCount)
    val globalBias   = out Bits(10 bits)
    val groupBias    = out Vec(Bits(10 bits), GroupCount)
    val biasEnable   = out Bool()

    // 十组独立的 12 位 ADC 结果输入，分别通过 valid/ready 握手。
    val adcResults = Vec(slave(Stream(Bits(AdcWidth bits))), GroupCount)

    // 实时忙状态、转换超时脉冲、采集顺序错误脉冲及清理请求。
    val busy          = out Bool()
    val timeout       = out Bool()
    val captureError  = out Bool()
    val flush         = out Bool()

    // 串行数据、数据有效标志和每 20 位发送字的末位标志。
    val serialValid  = out Bool()
    val serialBit    = out Bool()
    val endOfWord    = out Bool()
  }
  noIoPrefix()

  // 二、子模块例化及发送时钟域
  // SPI 接收/发送、SPI 命令解析和配置寄存器构成控制通路。
  val spiTransport = new SpiTransport()
  val spiProtocol  = new SpiConfigProtocol()
  val config       = new ConfigRegisters()
  // 采集、帧缓存/组帧及线路发送构成数字数据通路。
  val acquisition  = new Acquisition()
  val readout      = new DigitalReadout()
  val linkTx       = new LinkTx()
  // 通过独立时钟域描述串行器使用的 txClk 和 txReset。
  val txClock = ClockDomain(
    io.txClk,
    io.txReset,
    config = ClockDomainConfig(resetKind = SYNC, resetActiveLevel = HIGH)
  )
  // ClockingArea 内的 Serializer20 寄存器使用发送时钟和复位。
  val serializer = new ClockingArea(txClock) {
    val core = new Serializer20()
  }

  // 三、SPI 物理层：把芯片 SPI 引脚连接到字节收发模块。
  spiTransport.io.sclk := io.spiSclk
  spiTransport.io.mosi := io.spiMosi
  spiTransport.io.csN  := io.spiCsN
  io.spiMiso       := spiTransport.io.miso
  io.spiMisoEnable := spiTransport.io.misoEnable

  // 四、SPI 命令解析：RX 字节流送入解析器，TX 响应送回 SPI 物理层。
  // >> 连接握手和载荷；事务开始、结束及短字节标志另行连接。
  spiTransport.io.rx >> spiProtocol.io.rx
  spiTransport.io.rxAccept := spiProtocol.io.rxAccept
  spiProtocol.io.tx >> spiTransport.io.tx
  spiProtocol.io.transactionStart := spiTransport.io.transactionStart
  spiProtocol.io.transactionEnd   := spiTransport.io.transactionEnd
  spiProtocol.io.partialByte      := spiTransport.io.partialByte
  spiProtocol.io.selected         := spiTransport.io.selected

  // 五、SPI 与配置寄存器：地址确定后立即组合读出，完整合法帧结束时提交访问。
  spiProtocol.io.configRequest >> config.io.request
  config.io.readAddress := spiProtocol.io.readAddress
  spiProtocol.io.readData := config.io.readData
  spiProtocol.io.status := config.io.statusByte

  // 采集和缓存状态还要送给配置模块，以便 SPI 查询状态及记录错误。
  config.io.busy         := acquisition.io.busy
  config.io.timeout      := acquisition.io.timeout
  config.io.captureError := readout.io.captureError
  config.io.buffersFull  := readout.io.buffersFull
  config.io.spiError     := spiProtocol.io.frameError || spiTransport.io.rxOverflow || spiTransport.io.txUnderflow

  // 六、外部触发和软件触发仲裁：任意一个有效都可以提出采集请求。
  // 两者同时有效时外部触发优先，软件触发继续保持 pending，直到下次被接收。
  acquisition.io.trigger.valid := io.externalTrigger.valid || config.io.softTrigger.valid
  io.externalTrigger.ready := acquisition.io.trigger.ready
  config.io.softTrigger.ready := acquisition.io.trigger.ready && !io.externalTrigger.valid
  // 外部取消和 SPI 取消命令只要有一个有效，就通知采集模块。
  acquisition.io.cancel := io.cancel || config.io.cancelPulse

  // 七、活动配置连接到采集控制，决定模拟复位、积分、稳定等待、转换超时及增益。
  // 提交当拍暂停接收触发，使下一次握手锁存的增益和时序与模拟输出一致。
  acquisition.io.enable            := config.io.acquisitionEnable && !config.io.committing
  acquisition.io.integrationCycles := config.io.integrationCycles
  acquisition.io.settleCycles      := config.io.settleCycles
  acquisition.io.watchdogCycles    := config.io.watchdogCycles
  acquisition.io.resetWidthCycles  := config.io.resetWidthCycles
  acquisition.io.gainMasks         := config.io.gainMasks

  // 八、ADC 和采集样本连接：每组 ADC 先交给采集模块，再送往对应的帧缓存。
  // for 循环在硬件展开时建立十组并行数据流连接。
  for (group <- 0 until GroupCount) {
    io.adcResults(group) >> acquisition.io.results(group)
    acquisition.io.groups(group) >> readout.io.groups(group)
  }

  // 九、采集与读出控制：预约写缓存成功后才接受触发。
  // 采集异常通知缓存丢弃未完成帧，缓存发现的错误也反馈给采集状态机。
  acquisition.io.captureStart >> readout.io.start
  readout.io.abort := acquisition.io.captureAbort
  acquisition.io.captureError := readout.io.captureError
  acquisition.io.flushDone    := io.flushDone

  // 十、读出与发送：组帧字节流进入 LinkTx，由其跨时钟 FIFO 传到发送时钟域。
  readout.io.bytes >> linkTx.io.bytes
  linkTx.io.txClk   := io.txClk
  linkTx.io.txReset := io.txReset

  // 串行器直接消费发送域的 20 位字，MSB 先发，输出位时钟为 txClk。
  linkTx.io.words >> serializer.core.io.words
  io.serialValid := serializer.core.io.serialValid
  io.serialBit   := serializer.core.io.serialBit
  io.endOfWord   := serializer.core.io.endOfWord

  // 十一、将内部的模拟控制、采集状态和活动偏置配置映射到芯片外部端口。
  io.afeReset    := acquisition.io.afeReset
  io.integrate   := acquisition.io.integrate
  io.sampleHold  := acquisition.io.sampleHold
  io.scanChannel := acquisition.io.scanChannel
  acquisition.io.convert >> io.convert
  io.flush       := acquisition.io.flush
  io.busy        := acquisition.io.busy
  io.timeout     := acquisition.io.timeout
  io.captureError := readout.io.captureError

  io.afeGainMasks := config.io.gainMasks
  io.globalBias   := config.io.globalBias
  io.groupBias    := config.io.groupBias
  io.biasEnable   := config.io.biasEnable
}
