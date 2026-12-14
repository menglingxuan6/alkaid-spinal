package alkaid

import spinal.core._
import spinal.lib._

// 8位转10位线路编码器，当前只有接口和直通占位。
// 正式版本需要实现8b/10b编码、运行差异更新和控制码。
case class LineEncoder() extends Component {
  val io = new Bundle {
    val bytes   = slave(Stream(LineByte()))
    val symbols = master(Stream(Bits(10 bits)))
  }
  noIoPrefix()

  // 占位实现：暂时把8位数据补两个0直接透传
  io.symbols.valid   := io.bytes.valid
  io.bytes.ready     := io.symbols.ready
  io.symbols.payload := B(0, 2 bits) ## io.bytes.payload.data

  // TODO: 替换为8b/10b编码表、差异控制和控制码处理
}
