package alkaid

import spinal.core._
import spinal.lib._

// 4 字节全双工 SPI 命令解析器。
// 主机发送：控制字节、地址、数据高 8 位、数据低 8 位。
// 芯片在同一帧内返回：0xA5、状态、读数据高 8 位、读数据低 8 位。
// 控制字节 bit7=0 为写、bit7=1 为读，bit6..0 必须为 0。
case class SpiConfigProtocol() extends Component {
  // 一、字节接口和帧边界信号
  val io = new Bundle {
    // RX 为 Flow，只有 valid 和 payload；rxAccept 单独指示是否可以接收。
    // TX 为 Stream，返回字节由 SPI 物理层握手接收。
    val rx       = slave(Flow(Bits(8 bits)))
    val rxAccept = out Bool()
    val tx       = master(Stream(Bits(8 bits)))

    // 片选边界、未接满整字节的错误指示以及当前 SPI 选中状态。
    val transactionStart = in Bool()
    val transactionEnd   = in Bool()
    val partialByte      = in Bool()
    val selected         = in Bool()

    // 寄存器模块的状态字节以及本帧格式检查结果。
    val status      = in Bits(8 bits)
    val frameError  = out Bool()

    // 地址锁存后立即组合读出寄存器，使读数据能在同一帧的第三、第四字节返回。
    val readAddress = out UInt(8 bits)
    val readData    = in Bits(16 bits)

    // 向配置寄存器提交解析完成的读写请求。
    val configRequest = master(Stream(ConfigRequest()))
  }
  noIoPrefix()

  // 二、接收字节和帧解析寄存器
  // 接收侧不设 FIFO，只要 SPI 时序满足系统时钟采样要求，就可以逐字节直接处理。
  io.rxAccept := True

  // byteIndex 记录已收到的字节数，其余寄存器分别保存命令、地址及数据高低字节。
  val byteIndex   = Reg(UInt(4 bits)) init 0
  val cmd         = Reg(Bits(8 bits)) init 0
  val addr        = Reg(Bits(8 bits)) init 0
  val dataHigh    = Reg(Bits(8 bits)) init 0
  val dataLow     = Reg(Bits(8 bits)) init 0
  // frameError 记录上一帧格式错误，在下一帧开始时清除；statusLatch 保存帧开始时的状态。
  val frameError  = RegInit(False)
  val statusLatch = Reg(Bits(8 bits)) init 0

  // 响应字节索引：0=A5，1=状态，2=读数据高字节，3=读数据低字节。
  val txIndex = Reg(UInt(3 bits)) init 0

  // 三、帧起始及逐字节解析
  // 锁存的地址直接送至配置模块组合读端口，供后两个 MISO 字节使用。
  io.readAddress := addr.asUInt

  when(io.transactionStart) {
    // CS 拉低后重新开始计数，并保存本帧返回用的状态快照。
    byteIndex   := 0
    frameError  := False
    statusLatch := io.status
  }

  // 每收到一个完整字节，根据从 0 开始的字节索引保存到对应的寄存器。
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

  // 四、帧完整性检查及寄存器访问请求
  // 合法帧必须包含恰好 4 个字节、没有残缺字节，并且命令低 7 位全部为 0。
  val reservedBitsError = cmd(6 downto 0) =/= 0
  val validFrame = (byteIndex === 4) && !io.partialByte && !reservedBitsError

  when(io.transactionEnd) {
    // CS 释放时记录格式错误，响应字节索引恢复为下一帧的起始值。
    frameError := !validFrame
    txIndex    := 0
  }

  // 仅在完整、无保留位错误的 4 字节帧结束时提交一次寄存器访问。
  io.configRequest.valid           := io.transactionEnd && validFrame
  // 命令 bit7=0 为写，所以取反得到内部 write 标志；拼接两个数据字节形成 16 位值。
  io.configRequest.payload.write   := !cmd(7)
  io.configRequest.payload.address := addr.asUInt
  io.configRequest.payload.data    := dataHigh ## dataLow

  // 五、构造 MISO 全双工返回字节。
  // 字节 0 为 A5 标识，字节 1 为状态快照，字节 2～3 为读数据高低位；写操作返回 0。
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

  // 六、返回字节索引：SpiTransport 在每个返回字节开始采样时拉高 tx.ready。
  // 握手成功才推进索引，使下一个返回字节可以提前准备；发送完 4 个字节后停止供数。
  when(io.tx.fire) {
    when(txIndex =/= 4) {
      txIndex := txIndex + 1
    }
  }

  io.frameError := frameError
}
