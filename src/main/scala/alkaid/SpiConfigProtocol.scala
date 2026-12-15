package alkaid

import spinal.core._
import spinal.lib._

// 4 字节全双工 SPI 命令解析器。
// 主机发送：控制字节、地址、数据高 8 位、数据低 8 位。
// 芯片在同一帧内返回：0xA5、状态、读数据高 8 位、读数据低 8 位。
// 控制字节 bit7=0 为写、bit7=1 为读，bit6..0 必须为 0。
case class SpiConfigProtocol() extends Component {
  val io = new Bundle {
    val rx       = slave(Flow(Bits(8 bits)))
    val rxAccept = out Bool()
    val tx       = master(Stream(Bits(8 bits)))

    val transactionStart = in Bool()
    val transactionEnd   = in Bool()
    val partialByte      = in Bool()
    val selected         = in Bool()

    val status      = in Bits(8 bits)
    val frameError  = out Bool()

    // 地址锁存后立即组合读出寄存器，使读数据能在同一帧的第 2、3 字节返回。
    val readAddress = out UInt(8 bits)
    val readData    = in Bits(16 bits)

    val configRequest = master(Stream(ConfigRequest()))
  }
  noIoPrefix()

  // 接收侧不设 FIFO：一个 SPI 字节至少需要 8 个 SCLK，系统时钟有充足时间逐字节处理。
  io.rxAccept := True

  val byteIndex   = Reg(UInt(4 bits)) init 0
  val cmd         = Reg(Bits(8 bits)) init 0
  val addr        = Reg(Bits(8 bits)) init 0
  val dataHigh    = Reg(Bits(8 bits)) init 0
  val dataLow     = Reg(Bits(8 bits)) init 0
  val frameError  = RegInit(False)
  val statusLatch = Reg(Bits(8 bits)) init 0

  // 响应字节索引：0=A5，1=状态，2=读数据高字节，3=读数据低字节。
  val txIndex = Reg(UInt(3 bits)) init 0

  io.readAddress := addr.asUInt

  when(io.transactionStart) {
    byteIndex   := 0
    frameError  := False
    statusLatch := io.status
  }

  when(io.rx.fire) {
    switch(byteIndex) {
      is(0) { cmd      := io.rx.payload }
      is(1) { addr     := io.rx.payload }
      is(2) { dataHigh := io.rx.payload }
      is(3) { dataLow  := io.rx.payload }
    }
    // 饱和到 15，避免超过 16 字节后计数回绕而误判为合法 4 字节帧。
    when(byteIndex =/= 15) {
      byteIndex := byteIndex + 1
    }
  }

  val reservedBitsError = cmd(6 downto 0) =/= 0
  val validFrame = (byteIndex === 4) && !io.partialByte && !reservedBitsError

  when(io.transactionEnd) {
    frameError := !validFrame
    txIndex    := 0
  }

  // 仅在完整、无保留位错误的 4 字节帧结束时提交一次寄存器访问。
  io.configRequest.valid           := io.transactionEnd && validFrame
  io.configRequest.payload.write   := !cmd(7)
  io.configRequest.payload.address := addr.asUInt
  io.configRequest.payload.data    := dataHigh ## dataLow

  // 全双工返回字节：前两字节与命令无关，后两字节只在读操作时返回寄存器值。
  io.tx.valid   := io.selected && (txIndex < 4)
  io.tx.payload := B"8'hA5"
  switch(txIndex) {
    is(0) { io.tx.payload := B"8'hA5" }
    is(1) { io.tx.payload := statusLatch }
    is(2) {
      io.tx.payload := Mux(cmd(7), io.readData(15 downto 8), B(0, 8 bits))
    }
    is(3) {
      io.tx.payload := Mux(cmd(7), io.readData(7 downto 0), B(0, 8 bits))
    }
  }

  // SpiTransport 在每个返回字节开始采样时拉高 tx.ready。
  when(io.tx.fire) {
    when(txIndex =/= 4) {
      txIndex := txIndex + 1
    }
  }

  io.frameError := frameError
}
