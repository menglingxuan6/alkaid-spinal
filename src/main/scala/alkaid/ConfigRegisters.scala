package alkaid

import spinal.core._
import spinal.lib._

// 配置寄存器：影子配置、活动配置、状态和命令动作。
// 地址表：
//   0x00 系统控制
//   0x01 状态
//   0x02 提交配置
//   0x03 软件触发
//   0x04 取消采集
//   0x10 影子积分周期
//   0x11 影子通道稳定时间
//   0x12 影子转换超时
//   0x13 影子模拟复位宽度
//   0x14～0x17 对应的活动值，只读
//   0x20～0x29 十组增益掩码
//   0x30 全局偏置
//   0x31～0x3A 十组偏置微调
//   0x7E 设备编号
//   0x7F 通信测试寄存器
case class ConfigRegisters() extends Component {
  import AlkaidConfig._

  val io = new Bundle {
    val request  = slave(Stream(ConfigRequest()))
    val response = master(Stream(ConfigResponse()))

    val busy          = in Bool()
    val timeout       = in Bool()
    val captureError  = in Bool()
    val buffersFull   = in Bool()

    val softTrigger   = master(Event)
    val cancelPulse   = out Bool()

    val acquisitionEnable = out Bool()
    val biasEnable        = out Bool()

    val integrationCycles = out UInt(16 bits)
    val settleCycles      = out UInt(16 bits)
    val watchdogCycles    = out UInt(16 bits)
    val resetWidthCycles  = out UInt(16 bits)
    val gainMasks         = out Vec(Bits(ChannelsPerGroup bits), GroupCount)

    val globalBias = out Bits(10 bits)
    val groupBias  = out Vec(Bits(10 bits), GroupCount)

    val statusByte = out Bits(8 bits)
    val statusWord = out Bits(16 bits)
  }
  noIoPrefix()

  // 系统控制
  val control = Reg(Bits(16 bits)) init 0
  io.acquisitionEnable := control(0)
  io.biasEnable        := control(1)

  // 影子配置
  val integrationShadow = Reg(UInt(16 bits)) init 1
  val settleShadow      = Reg(UInt(16 bits)) init 1
  val watchdogShadow    = Reg(UInt(16 bits)) init 1024
  val resetWidthShadow  = Reg(UInt(16 bits)) init 1
  val gainShadow        = Vec(Reg(Bits(ChannelsPerGroup bits)) init 0, GroupCount)
  val globalBiasShadow  = Reg(Bits(10 bits)) init 0
  val groupBiasShadow   = Vec(Reg(Bits(10 bits)) init 0, GroupCount)

  // 活动配置
  val integrationActive = Reg(UInt(16 bits)) init 1
  val settleActive      = Reg(UInt(16 bits)) init 1
  val watchdogActive    = Reg(UInt(16 bits)) init 1024
  val resetWidthActive  = Reg(UInt(16 bits)) init 1
  val gainActive        = Vec(Reg(Bits(ChannelsPerGroup bits)) init 0, GroupCount)
  val globalBiasActive  = Reg(Bits(10 bits)) init 0
  val groupBiasActive   = Vec(Reg(Bits(10 bits)) init 0, GroupCount)

  // 状态与错误
  val timeoutSticky     = RegInit(False)
  val captureErrorSticky = RegInit(False)
  val accessErrorSticky = RegInit(False)
  val triggerPending    = RegInit(False)

  val scratch = Reg(Bits(16 bits)) init B"16'h5AA5"

  val response = Reg(ConfigResponse())
  val responseValid = RegInit(False)
  io.response.valid := responseValid
  io.response.payload := response

  val address   = io.request.payload.address
  val write     = io.request.payload.write
  val writeData = io.request.payload.data

  val commitRequest = io.request.valid && write && address === 2 && writeData(0)
  val commitAccepted = commitRequest && !io.busy

  // 响应只能完成一个再接受下一个
  io.request.ready := (!responseValid || io.response.ready)

  val readData = Bits(16 bits)
  val badAddress = Bool()
  readData := 0
  badAddress := True

  switch(address) {
    is(0x00) {
      badAddress := False
      readData := control
      when(io.request.fire && write) { control := writeData }
    }
    is(0x01) {
      badAddress := False
      readData(0) := io.busy
      readData(1) := timeoutSticky
      readData(2) := captureErrorSticky
      readData(3) := accessErrorSticky
      readData(4) := triggerPending
      readData(5) := io.buffersFull
      when(io.request.fire && write) {
        when(writeData(1)) { timeoutSticky := False }
        when(writeData(2)) { captureErrorSticky := False }
        when(writeData(3)) { accessErrorSticky := False }
      }
    }
    is(0x02) {
      badAddress := !write
    }
    is(0x03) {
      badAddress := !write
      when(io.request.fire && write && writeData(0)) {
        triggerPending := True
      }
    }
    is(0x04) {
      badAddress := !write
    }
    is(0x10) {
      badAddress := False
      readData := integrationShadow.asBits
      when(io.request.fire && write) { integrationShadow := writeData.asUInt }
    }
    is(0x11) {
      badAddress := False
      readData := settleShadow.asBits
      when(io.request.fire && write) { settleShadow := writeData.asUInt }
    }
    is(0x12) {
      badAddress := False
      readData := watchdogShadow.asBits
      when(io.request.fire && write) { watchdogShadow := writeData.asUInt }
    }
    is(0x13) {
      badAddress := False
      readData := resetWidthShadow.asBits
      when(io.request.fire && write) { resetWidthShadow := writeData.asUInt }
    }
    is(0x14) {
      badAddress := write
      readData := integrationActive.asBits
    }
    is(0x15) {
      badAddress := write
      readData := settleActive.asBits
    }
    is(0x16) {
      badAddress := write
      readData := watchdogActive.asBits
    }
    is(0x17) {
      badAddress := write
      readData := resetWidthActive.asBits
    }
    is(0x30) {
      badAddress := False
      readData := B(0, 6 bits) ## globalBiasShadow
      when(io.request.fire && write) { globalBiasShadow := writeData(9 downto 0) }
    }
    is(0x7E) {
      badAddress := write
      readData := B"16'hA11D"
    }
    is(0x7F) {
      badAddress := False
      readData := scratch
      when(io.request.fire && write) { scratch := writeData }
    }
  }

  for (group <- 0 until GroupCount) {
    val groupAddr = 0x20 + group
    switch(address) {
      is(groupAddr) {
        badAddress := False
        readData := B(0, 16 - ChannelsPerGroup bits) ## gainShadow(group)
        when(io.request.fire && write) {
          gainShadow(group) := writeData(ChannelsPerGroup - 1 downto 0)
        }
      }
    }

    val biasAddr = 0x31 + group
    switch(address) {
      is(biasAddr) {
        badAddress := False
        readData := B(0, 6 bits) ## groupBiasShadow(group)
        when(io.request.fire && write) {
          groupBiasShadow(group) := writeData(9 downto 0)
        }
      }
    }
  }

  // 提交配置，整体切换活动寄存器
  when(commitAccepted) {
    integrationActive := integrationShadow
    settleActive      := settleShadow
    watchdogActive    := watchdogShadow
    resetWidthActive  := resetWidthShadow
    gainActive        := gainShadow
    globalBiasActive  := globalBiasShadow
    groupBiasActive   := groupBiasShadow
  }
  when(commitRequest && io.busy) {
    accessErrorSticky := True
  }

  // 软件触发保持有效直到被采集模块接受
  io.softTrigger.valid := triggerPending
  when(io.softTrigger.ready) {
    triggerPending := False
  }

  // 取消产生一个单周期脉冲
  io.cancelPulse := io.request.fire && write && address === 4 && writeData(0)

  // 外部错误进入粘滞状态
  when(io.timeout) { timeoutSticky := True }
  when(io.captureError) { captureErrorSticky := True }

  // 非法访问记录错误
  when(io.request.fire && badAddress) {
    accessErrorSticky := True
  }

  when(io.response.fire) {
    responseValid := False
  }
  when(io.request.fire) {
    responseValid := True
    response.data := Mux(write, B(0, 16 bits), readData)
    response.error := badAddress
  }

  io.integrationCycles := integrationActive
  io.settleCycles      := settleActive
  io.watchdogCycles    := watchdogActive
  io.resetWidthCycles  := resetWidthActive
  io.gainMasks         := gainActive
  io.globalBias        := globalBiasActive
  io.groupBias         := groupBiasActive

  val status = B(0, 10 bits) ## io.buffersFull ## triggerPending ## accessErrorSticky ##
    captureErrorSticky ## timeoutSticky ## io.busy
  io.statusWord := status
  io.statusByte := status(7 downto 0)
}
