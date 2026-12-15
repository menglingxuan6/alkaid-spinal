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
    // 帧结束时提交的一次寄存器访问；写操作在此生效，读操作用于检查非法地址。
    val request  = slave(Stream(ConfigRequest()))

    // 读数据在 SPI 地址字节收到后即可组合读出，供同一帧的后两个返回字节使用。
    val readAddress = in UInt(8 bits)
    val readData    = out Bits(16 bits)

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
  val timeoutSticky      = RegInit(False)
  val captureErrorSticky = RegInit(False)
  val accessErrorSticky  = RegInit(False)
  val triggerPending     = RegInit(False)

  val scratch = Reg(Bits(16 bits)) init B"16'h5AA5"

  val liveStatus = B(0, 10 bits) ## io.buffersFull ## triggerPending ## accessErrorSticky ##
    captureErrorSticky ## timeoutSticky ## io.busy
  io.statusWord := liveStatus
  io.statusByte := liveStatus(7 downto 0)

  // 纯组合读端口：用于同一 SPI 帧内返回 A5、状态、读数据高/低字节。
  def readValue(addr: UInt): Bits = {
    val value = Bits(16 bits)
    value := 0
    switch(addr) {
      is(0x00) { value := control }
      is(0x01) { value := liveStatus }
      is(0x10) { value := integrationShadow.asBits }
      is(0x11) { value := settleShadow.asBits }
      is(0x12) { value := watchdogShadow.asBits }
      is(0x13) { value := resetWidthShadow.asBits }
      is(0x14) { value := integrationActive.asBits }
      is(0x15) { value := settleActive.asBits }
      is(0x16) { value := watchdogActive.asBits }
      is(0x17) { value := resetWidthActive.asBits }
      is(0x30) { value := B(0, 6 bits) ## globalBiasShadow }
      is(0x7E) { value := B"16'hA11D" }
      is(0x7F) { value := scratch }
    }

    for (group <- 0 until GroupCount) {
      val groupAddr = 0x20 + group
      val biasAddr  = 0x31 + group
      switch(addr) {
        is(groupAddr) {
          value := B(0, 16 - ChannelsPerGroup bits) ## gainShadow(group)
        }
        is(biasAddr) {
          value := B(0, 6 bits) ## groupBiasShadow(group)
        }
      }
    }
    value
  }

  io.readData := readValue(io.readAddress)

  val address   = io.request.payload.address
  val write     = io.request.payload.write
  val writeData = io.request.payload.data

  // 帧结束后的访问请求在本拍完成；读数据已经通过 readValue 返回。
  io.request.ready := True
  val accessFire = io.request.fire

  def inRange(lo: Int, hi: Int): Bool = {
    (address >= U(lo, 8 bits)) && (address <= U(hi, 8 bits))
  }

  val readable = (address === 0x00) || (address === 0x01) ||
    inRange(0x10, 0x17) || inRange(0x20, 0x29) || inRange(0x30, 0x3A) ||
    (address === 0x7E) || (address === 0x7F)
  val writable = (address <= U(0x04, 8 bits)) || inRange(0x10, 0x13) ||
    inRange(0x20, 0x29) || inRange(0x30, 0x3A) || (address === 0x7F)
  val badAddress = Mux(write, !writable, !readable)

  val commitRequest  = accessFire && write && (address === 2) && writeData(0)
  val commitAccepted = commitRequest && !io.busy

  // 软件触发保持有效，直到采集模块真正握手接受。
  io.softTrigger.valid := triggerPending
  when(io.softTrigger.fire) {
    triggerPending := False
  }

  // 写操作。
  when(accessFire && write) {
    switch(address) {
      is(0x00) {
        control := writeData
      }
      is(0x01) {
        when(writeData(1)) { timeoutSticky := False }
        when(writeData(2)) { captureErrorSticky := False }
        when(writeData(3)) { accessErrorSticky := False }
      }
      is(0x03) {
        when(writeData(0)) { triggerPending := True }
      }
      is(0x10) { integrationShadow := writeData.asUInt }
      is(0x11) { settleShadow := writeData.asUInt }
      is(0x12) { watchdogShadow := writeData.asUInt }
      is(0x13) { resetWidthShadow := writeData.asUInt }
      is(0x30) { globalBiasShadow := writeData(9 downto 0) }
      is(0x7F) { scratch := writeData }
    }

    for (group <- 0 until GroupCount) {
      val groupAddr = 0x20 + group
      val biasAddr  = 0x31 + group
      switch(address) {
        is(groupAddr) {
          gainShadow(group) := writeData(ChannelsPerGroup - 1 downto 0)
        }
        is(biasAddr) {
          groupBiasShadow(group) := writeData(9 downto 0)
        }
      }
    }
  }

  // 提交配置：把整套影子寄存器原子切换到活动寄存器。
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

  // 取消产生一个单周期脉冲。
  io.cancelPulse := accessFire && write && (address === 4) && writeData(0)

  // 外部错误进入粘滞状态。
  when(io.timeout) { timeoutSticky := True }
  when(io.captureError) { captureErrorSticky := True }

  // 非法访问记录错误。
  when(accessFire && badAddress) {
    accessErrorSticky := True
  }

  io.integrationCycles := integrationActive
  io.settleCycles      := settleActive
  io.watchdogCycles    := watchdogActive
  io.resetWidthCycles  := resetWidthActive
  io.gainMasks         := gainActive
  io.globalBias        := globalBiasActive
  io.groupBias         := groupBiasActive
}
