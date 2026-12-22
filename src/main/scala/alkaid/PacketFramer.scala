package alkaid
//包含了组帧状态机，CRC寄存器，CRC组合计算逻辑
import spinal.core._
import spinal.lib._

// 把帧缓存的120个16位样本转换成246字节帧：
// BC BC、240字节样本、3C 3C、循环冗余校验高低字节。
// CRC-16/CCITT-FALSE 覆盖前 244 个字节（帧头、样本和帧尾）。
case class PacketFramer() extends Component {
  // 一、数据接口：输入 16 位样本及样本末标志，输出 8 位字节及帧末标志。
  val io = new Bundle {
    val sample = slave(Stream(FrameSample()))
    val bytes  = master(Stream(FrameByte()))
  }
  noIoPrefix()

  // 二、组帧的八个状态，每个状态对应一个要产生的字节或等待条件。
  object Phase extends SpinalEnum {
    val HeaderFirst, HeaderSecond, SampleHigh, SampleLow,
        TailFirst, TailSecond, CrcHigh, CrcLow = newElement()
  }

  // 复位后等待第一个样本，lowByte 暂存当前样本低字节，lastSample 暂存样本末标志。
  val phase      = RegInit(Phase.HeaderFirst)
  val lowByte    = Reg(Bits(8 bits)) init 0
  val lastSample = Reg(Bool()) init False
  // CRC 使用 16 位寄存器保存累计值，每帧初值为 0xFFFF。
  val crc        = Reg(Bits(16 bits)) init B"16'hFFFF"

  // 三、组合输出默认值及帧结束标记。
  // 默认不接收样本；具体状态决定输出字节是否有效及何时拉高样本 ready。
  io.sample.ready := False
  io.bytes.valid := True
  io.bytes.payload.data := 0
  // 整帧 last 只在 CRC 低字节状态有效，供下游标记帧结束。
  io.bytes.payload.last := phase === Phase.CrcLow

  // 四、八状态组帧状态机。只有对应字节完成握手，才推进状态。
  switch(phase) {
    is(Phase.HeaderFirst) {
      // 第一个帧头 BC：等待缓存已有有效样本，防止空闲期间凭空产生帧头。
      // 此时保持 sample.ready 为 False，首个样本留给 SampleHigh 状态读取。
      io.bytes.payload.data := B"8'hBC"
      io.bytes.valid := io.sample.valid
      when(io.bytes.fire) {
        phase := Phase.HeaderSecond
      }
    }
    is(Phase.HeaderSecond) {
      // 第二个帧头 BC：帧头结束后开始发送第一个 16 位样本。
      io.bytes.payload.data := B"8'hBC"
      when(io.bytes.fire) {
        phase := Phase.SampleHigh
      }
    }
    is(Phase.SampleHigh) {
      // 样本高字节：把输入样本的高 8 位直接交给下游，握手时保存低 8 位和 last。
      io.bytes.payload.data := io.sample.payload.data(15 downto 8)
      io.bytes.valid := io.sample.valid
      io.sample.ready := io.bytes.ready
      // 样本输入和高字节输出共享握手条件，在同一拍完成传输。
      when(io.sample.fire) {
        lowByte    := io.sample.payload.data(7 downto 0)
        lastSample := io.sample.payload.last
        phase      := Phase.SampleLow
      }
    }
    is(Phase.SampleLow) {
      // 样本低字节：发送之前保存的低 8 位，无需再次读取帧缓存。
      io.bytes.payload.data := lowByte
      when(io.bytes.fire) {
        phase := Phase.SampleHigh
        // 如果刚发送的是最后一个样本，直接转入帧尾状态。
        when(lastSample) {
          phase := Phase.TailFirst
        }
      }
    }
    is(Phase.TailFirst) {
      // 第一个帧尾字节 3C。
      io.bytes.payload.data := B"8'h3C"
      when(io.bytes.fire) {
        phase := Phase.TailSecond
      }
    }
    is(Phase.TailSecond) {
      // 第二个帧尾字节 3C，其握手完成时 CRC 的最后一个计算字节也已处理。
      io.bytes.payload.data := B"8'h3C"
      when(io.bytes.fire) {
        phase := Phase.CrcHigh
      }
    }
    is(Phase.CrcHigh) {
      // 发送累计 CRC 的高 8 位。
      io.bytes.payload.data := crc(15 downto 8)
      when(io.bytes.fire) {
        phase := Phase.CrcLow
      }
    }
    is(Phase.CrcLow) {
      // 发送 CRC 的低 8 位，同时 last 有效；握手后返回第一个帧头等待下一帧。
      io.bytes.payload.data := crc(7 downto 0)
      when(io.bytes.fire) {
        phase := Phase.HeaderFirst
      }
    }
  }

  // 五、CRC 累计和帧间初始化。
  // 每个覆盖范围内的输出字节完成握手时更新一次，暂停传输时保持 CRC 原值。
  when(io.bytes.fire) {
    when(phase === Phase.CrcLow) {
      // 当前帧的 CRC 已发送完毕，重新装载初值用于下一帧。
      crc := B"16'hFFFF"
    } elsewhen (phase =/= Phase.CrcHigh) {
      // 前 244 个字节参与计算，两个 CRC 字节排除在各自帧的校验计算之外。//组帧器调用CRC
      crc := Crc16.update(io.bytes.payload.data, crc)
    }
  }
}
