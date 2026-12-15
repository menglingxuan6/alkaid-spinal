package alkaid

// 芯片固定参数集中放在这里，避免各模块各自定义常量
object AlkaidConfig {
  // 当前阵列为10组，每组12通道，共120通道
  val GroupCount        = 10
  val ChannelsPerGroup  = 12
  val ChannelWidth      = 4
  val GroupWidth        = 4

  // 模数转换结果宽度与缓存字宽
  val AdcWidth          = 12
  val WordWidth         = 16

  // 一个完整样本被扩展为16位，低3位为保留填充
  val SamplePaddingWidth = 3
}

//啊啊啊啊啊啊