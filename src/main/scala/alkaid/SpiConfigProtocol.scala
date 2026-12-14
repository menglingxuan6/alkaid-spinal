package alkaid

import spinal.core._
import spinal.lib._

// 4字节SPI命令解析器，把字节流转换为配置寄存器请求。
// 帧格式：
//   主机发送：控制字节、地址、数据高8位、数据低8位
//   芯片返回：0xA5、状态、返回数据高8位、返回数据低8位
case class SpiConfigProtocol() extends Component {
  val io = new Bundle {
    val rx           = slave(Flow(Bits(8 bits)))
    val rxAccept     = out Bool()
    val tx           = master(Stream(Bits(8 bits)))

    val transactionStart = in Bool()
    val transactionEnd   = in Bool()
    val partialByte      = in Bool()
    val selected         = in Bool()

    val status          = in Bits(8 bits)
    val frameError      = out Bool()

    val configRequest  = master(Stream(ConfigRequest()))
    val configResponse = slave(Stream(ConfigResponse()))
  }
  noIoPrefix()

  val rxFifo = StreamFifo(Bits(8 bits), 8)
  val txFifo = StreamFifo(Bits(8 bits), 8)

  rxFifo.io.push.valid   := io.rx.valid
  rxFifo.io.push.payload := io.rx.payload
  io.rxAccept := rxFifo.io.push.ready
  rxFifo.io.pop.ready := True

  io.tx << txFifo.io.pop

  // 命令字段
  val byteIndex   = Reg(UInt(3 bits)) init 0
  val inFrame     = RegInit(False)
  val cmd         = Reg(Bits(8 bits)) init 0
  val addr        = Reg(Bits(8 bits)) init 0
  val dataHigh    = Reg(Bits(8 bits)) init 0
  val dataLow     = Reg(Bits(8 bits)) init 0
  val frameError  = RegInit(False)

  // 配置请求
  val requestPending = RegInit(False)
  val readRequest    = RegInit(False)

  // 返回数据
  val responseData = Reg(Bits(16 bits)) init 0
  val responseValid = RegInit(False)
  io.configResponse.ready := True

  when(io.transactionStart) {
    byteIndex  := 0
    inFrame    := True
    frameError := False
  }

  val rxByte = rxFifo.io.pop
  when(rxByte.fire) {
    switch(byteIndex) {
      is(0) { cmd := rxByte.payload }
      is(1) { addr := rxByte.payload }
      is(2) { dataHigh := rxByte.payload }
      is(3) { dataLow  := rxByte.payload }
    }
    byteIndex := byteIndex + 1
  }

  val reservedBitsError = cmd(6 downto 0) =/= 0

  when(io.transactionEnd) {
    inFrame := False
    frameError := io.partialByte || (byteIndex =/= 4) || reservedBitsError
    when(byteIndex === 4 && !io.partialByte && !reservedBitsError && !requestPending) {
      requestPending := True
      readRequest := cmd(7)
    }
  }

  io.configRequest.valid := requestPending
  io.configRequest.payload.write   := !cmd(7)
  io.configRequest.payload.address := addr.asUInt
  io.configRequest.payload.data    := dataHigh ## dataLow
  when(io.configRequest.fire) {
    requestPending := False
  }

  when(io.configResponse.valid) {
    responseData  := io.configResponse.payload.data
    responseValid := True
  }
  when(io.transactionStart) {
    responseValid := False
  }

  // 返回字节压入发送缓存。
  // 说明：这里先把0xA5、状态和返回数据依次入队，实际设计需要与
  // SpiTransport逐拍对齐后再细化。
  val pushPhase  = Reg(UInt(2 bits)) init 0
  val pushing    = RegInit(False)
  txFifo.io.push.valid := False
  txFifo.io.push.payload := 0
  when(io.transactionStart) {
    pushPhase := 0
    pushing   := True
  }
  when(pushing && txFifo.io.push.ready) {
    txFifo.io.push.valid := True
    switch(pushPhase) {
      is(0) { txFifo.io.push.payload := B"8'hA5" }
      is(1) { txFifo.io.push.payload := io.status }
      is(2) { txFifo.io.push.payload := Mux(readRequest && responseValid, responseData(15 downto 8), B(0, 8 bits)) }
      is(3) { txFifo.io.push.payload := Mux(readRequest && responseValid, responseData(7 downto 0), B(0, 8 bits)) }
    }
    pushPhase := pushPhase + 1
    when(pushPhase === 3) {
      pushing := False
    }
  }

  io.frameError := frameError
}
