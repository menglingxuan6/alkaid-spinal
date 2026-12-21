package alkaid

import spinal.core._

// RTL 生成入口：运行该 Scala 对象，由 SpinalHDL 展开顶层及各子模块并生成 Verilog。
object AlkaidMain extends App {
  // 指定数字顶层 AlkaidChipTop，生成 RTL 后输出被裁剪的无用信号信息。
  SpinalConfig(
    // 生成文件存放在工程的 rtl 目录。
    targetDirectory = "rtl",
    // 每个硬件 Component 独立生成一个 Verilog 模块文件，便于综合和查看模块层次。
    oneFilePerComponent = true,
    // 默认时钟域使用高电平有效的同步复位，可被模块的显式时钟域配置覆盖。
    defaultConfigForClockDomains = ClockDomainConfig(
      resetKind = SYNC,
      resetActiveLevel = HIGH
    )
  ).generateVerilog(AlkaidChipTop()).printPruned()
}
