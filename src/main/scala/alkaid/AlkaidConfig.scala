package alkaid

// 芯片固定参数集中放在这里，避免各模块各自定义常量
object AlkaidConfig {
  // 当前阵列为10组，每组12通道，共120通道
  val GroupCount        = 10
  val ChannelsPerGroup  = 12
  // 通道号和组号均使用 4 位无符号数表示，覆盖各自的有效编号范围。
  val ChannelWidth      = 4
  val GroupWidth        = 4

  // 模数转换结果宽度与缓存字宽
  val AdcWidth          = 12
  val WordWidth         = 16

  // 16 位样本 = 12 位 ADC 结果 + 1 位增益状态 + 3 位固定填充。
  // bit[15:4] 为 ADC，bit[3] 为增益，bit[2:0] 为固定 0。
  val SamplePaddingWidth = 3
}
