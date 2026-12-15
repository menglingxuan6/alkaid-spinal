package alkaid

import spinal.core._
import spinal.lib._

// ALKAID完整数字芯片顶层。
// 目前把SPI配置通路、采集、帧缓存、组帧和发送链路连接在一起。
// 线路编码器和循环冗余校验先保留接口，后续替换实现。
case class AlkaidChipTop() extends Component {
  import AlkaidConfig._

  val io = new Bundle {
    // SPI引脚
    val spiSclk = in Bool()
    val spiMosi = in Bool()
    val spiCsN  = in Bool()
    val spiMiso = out Bool()
    val spiMisoEnable = out Bool()

    // 系统时钟与复位
    val txClk   = in Bool()
    val txReset = in Bool()

    // 外部触发和取消
    val externalTrigger = slave(Event)
    val cancel          = in Bool()

    // 模拟前端控制
    val afeReset   = out Bool()
    val integrate  = out Bool()
    val sampleHold = out Bool()
    val scanChannel = out UInt(ChannelWidth bits)
    val convert    = master(Event)
    val flushDone  = in Bool()
    val afeGainMasks = out Vec(Bits(ChannelsPerGroup bits), GroupCount)
    val globalBias   = out Bits(10 bits)
    val groupBias    = out Vec(Bits(10 bits), GroupCount)
    val biasEnable   = out Bool()

    // 十组模数转换结果
    val adcResults = Vec(slave(Stream(Bits(AdcWidth bits))), GroupCount)

    // 状态输出
    val busy          = out Bool()
    val timeout       = out Bool()
    val captureError  = out Bool()
    val flush         = out Bool()

    // 发送输出
    val serialValid  = out Bool()
    val serialBit    = out Bool()
    val endOfWord    = out Bool()
  }
  noIoPrefix()

  val spiTransport = new SpiTransport()
  val spiProtocol  = new SpiConfigProtocol()
  val config       = new ConfigRegisters()
  val acquisition  = new Acquisition()
  val readout      = new DigitalReadout()
  val linkTx       = new LinkTx()
  val txClock = ClockDomain(
    io.txClk,
    io.txReset,
    config = ClockDomainConfig(resetKind = SYNC, resetActiveLevel = HIGH)
  )
  val serializer = new ClockingArea(txClock) {
    val core = new Serializer20()
  }

  // SPI物理层
  spiTransport.io.sclk := io.spiSclk
  spiTransport.io.mosi := io.spiMosi
  spiTransport.io.csN  := io.spiCsN
  io.spiMiso       := spiTransport.io.miso
  io.spiMisoEnable := spiTransport.io.misoEnable

  // SPI命令解析
  spiTransport.io.rx >> spiProtocol.io.rx
  spiTransport.io.rxAccept := spiProtocol.io.rxAccept
  spiProtocol.io.tx >> spiTransport.io.tx
  spiProtocol.io.transactionStart := spiTransport.io.transactionStart
  spiProtocol.io.transactionEnd   := spiTransport.io.transactionEnd
  spiProtocol.io.partialByte      := spiTransport.io.partialByte
  spiProtocol.io.selected         := spiTransport.io.selected

  // SPI与配置寄存器：同一帧内用组合读端口返回读数据，帧结束时提交写操作。
  spiProtocol.io.configRequest >> config.io.request
  config.io.readAddress := spiProtocol.io.readAddress
  spiProtocol.io.readData := config.io.readData
  spiProtocol.io.status := config.io.statusByte

  config.io.busy         := acquisition.io.busy
  config.io.timeout      := acquisition.io.timeout
  config.io.captureError := readout.io.captureError
  config.io.buffersFull  := readout.io.buffersFull

  // 触发合并：外部触发与软件触发
  acquisition.io.trigger.valid := io.externalTrigger.valid || config.io.softTrigger.valid
  io.externalTrigger.ready := acquisition.io.trigger.ready
  config.io.softTrigger.ready := acquisition.io.trigger.ready && !io.externalTrigger.valid
  acquisition.io.cancel := io.cancel || config.io.cancelPulse

  // 活动配置到采集控制
  acquisition.io.enable             := config.io.acquisitionEnable
  acquisition.io.integrationCycles := config.io.integrationCycles
  acquisition.io.settleCycles      := config.io.settleCycles
  acquisition.io.watchdogCycles    := config.io.watchdogCycles
  acquisition.io.resetWidthCycles  := config.io.resetWidthCycles
  acquisition.io.gainMasks         := config.io.gainMasks

  // 模数转换结果与采集样本
  for (group <- 0 until GroupCount) {
    io.adcResults(group) >> acquisition.io.results(group)
    acquisition.io.groups(group) >> readout.io.groups(group)
  }

  // 采集与读出
  acquisition.io.captureStart >> readout.io.start
  readout.io.abort := acquisition.io.captureAbort
  acquisition.io.captureError := readout.io.captureError
  acquisition.io.flushDone    := io.flushDone

  // 读出与发送
  readout.io.bytes >> linkTx.io.bytes
  linkTx.io.txClk   := io.txClk
  linkTx.io.txReset := io.txReset

  // 串行器直接消费发送域的 20 位字，MSB 先发，输出位时钟为 txClk。
  linkTx.io.words >> serializer.core.io.words
  io.serialValid := serializer.core.io.serialValid
  io.serialBit   := serializer.core.io.serialBit
  io.endOfWord   := serializer.core.io.endOfWord

  // 外部输出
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
