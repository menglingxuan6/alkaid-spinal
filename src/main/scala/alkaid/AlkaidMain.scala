package alkaid

import spinal.core._

// 生成整个数字芯片的Verilog
object AlkaidMain extends App {
  SpinalConfig(
    targetDirectory = "rtl",
    oneFilePerComponent = true,
    defaultConfigForClockDomains = ClockDomainConfig(
      resetKind = SYNC,
      resetActiveLevel = HIGH
    )
  ).generateVerilog(AlkaidChipTop()).printPruned()
}
