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

  // 一、寄存器访问、状态输入及活动配置输出接口
  val io = new Bundle {
    // 帧结束时提交的一次寄存器访问；写操作在此生效，读操作用于检查非法地址。
    val request  = slave(Stream(ConfigRequest()))

    // 读数据在 SPI 地址字节收到后即可组合读出，供同一帧的后两个返回字节使用。
    val readAddress = in UInt(8 bits)
    val readData    = out Bits(16 bits)

    // 来自采集模块和帧缓存的实时状态，用于状态寄存器及错误记录。
    val busy          = in Bool()
    val timeout       = in Bool()
    val captureError  = in Bool()
    val buffersFull   = in Bool()
    val spiError      = in Bool()
    val committing    = out Bool()

    // 软件触发为可等待的 Event 握手，取消采集为单周期命令脉冲。
    val softTrigger   = master(Event)
    val cancelPulse   = out Bool()

    // 系统控制寄存器直接控制采集使能和偏置使能。
    val acquisitionEnable = out Bool()
    val biasEnable        = out Bool()

    // 采集控制使用的活动参数，时长单位为系统时钟周期。
    val integrationCycles = out UInt(16 bits)
    val settleCycles      = out UInt(16 bits)
    val watchdogCycles    = out UInt(16 bits)
    val resetWidthCycles  = out UInt(16 bits)
    val gainMasks         = out Vec(Bits(ChannelsPerGroup bits), GroupCount)

    // 模拟前端使用的活动全局偏置和十组偏置微调。
    val globalBias = out Bits(10 bits)
    val groupBias  = out Vec(Bits(10 bits), GroupCount)

    // 8 位状态供 SPI 每帧第二个返回字节使用，16 位状态供寄存器读回使用。
    val statusByte = out Bits(8 bits)
    val statusWord = out Bits(16 bits)
  }
  noIoPrefix()

  // 二、系统控制寄存器（0x00）
  // bit0 为采集总使能，bit1 为模拟偏置输出使能，复位后均关闭。
  val control = Reg(Bits(16 bits)) init 0
  io.acquisitionEnable := control(0)
  io.biasEnable        := control(1)

  // 三、影子配置寄存器
  // 主机可以分多次写入影子寄存器，等待统一提交后才应用到采集和偏置输出。
  // 积分、稳定和模拟复位时长默认 1 周期，单通道转换超时默认 1024 周期。
  val integrationShadow = Reg(UInt(16 bits)) init 1
  val settleShadow      = Reg(UInt(16 bits)) init 1
  val watchdogShadow    = Reg(UInt(16 bits)) init 1024
  val resetWidthShadow  = Reg(UInt(16 bits)) init 1
  // 每组 12 位增益掩码，bit n 对应本组第 n 个通道；偏置各占 10 位。
  val gainShadow        = Vec(Reg(Bits(ChannelsPerGroup bits)) init 0, GroupCount)
  val globalBiasShadow  = Reg(Bits(10 bits)) init 0
  val groupBiasShadow   = Vec(Reg(Bits(10 bits)) init 0, GroupCount)

  // 四、活动配置：当前真正控制采集和模拟前端的寄存器。
  // 与影子配置具有相同的初值，合法提交时将整套影子配置同时复制过来。
  val integrationActive = Reg(UInt(16 bits)) init 1
  val settleActive      = Reg(UInt(16 bits)) init 1
  val watchdogActive    = Reg(UInt(16 bits)) init 1024
  val resetWidthActive  = Reg(UInt(16 bits)) init 1
  val gainActive        = Vec(Reg(Bits(ChannelsPerGroup bits)) init 0, GroupCount)
  val globalBiasActive  = Reg(Bits(10 bits)) init 0
  val groupBiasActive   = Vec(Reg(Bits(10 bits)) init 0, GroupCount)

  // 五、状态与错误寄存器
  // Sticky 为粘滞错误，检测到错误后保持为 1，直到主机写 1 清除对应状态位。
  val timeoutSticky      = RegInit(False)
  val captureErrorSticky = RegInit(False)
  val accessErrorSticky  = RegInit(False)
  // 软件触发挂起标志，记录尚未被采集控制器接收的软触发请求。
  val triggerPending     = RegInit(False)

  // 通信测试寄存器（0x7F），主机可以通过写入和读回检查 SPI 通路。
  val scratch = Reg(Bits(16 bits)) init B"16'h5AA5"

  // 状态字位布局：bit5 双缓存满，bit4 软触发挂起，bit3 访问错误，
  // bit2 采集错误，bit1 转换超时，bit0 实时忙状态，bit[15:6] 固定为 0。
  val liveStatus = B(0, 10 bits) ## io.buffersFull ## triggerPending ## accessErrorSticky ##
    captureErrorSticky ## timeoutSticky ## io.busy
  io.statusWord := liveStatus
  io.statusByte := liveStatus(7 downto 0)

  // 六、寄存器组合读端口：SPI 地址收到后即可返回寄存器的 16 位内容。
  // switch 地址译码会综合为组合选择逻辑，不需要额外的读时钟周期。
  def readValue(addr: UInt): Bits = {
    val value = Bits(16 bits)
    // 未译码的地址返回 0，访问是否合法由后面的地址权限逻辑判断。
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

    // 十组增益和偏置地址连续分配，循环在硬件展开时生成十组地址译码逻辑。
    // 读回影子增益和影子偏置，不足 16 位的高位统一补 0。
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

  // 七、帧结束后的访问请求、地址权限判断
  val address   = io.request.payload.address
  val write     = io.request.payload.write
  val writeData = io.request.payload.data

  // 帧结束后的访问请求在本拍完成；读数据已经通过 readValue 返回。
  io.request.ready := True
  val accessFire = io.request.fire

  // 判断当前访问地址是否处于指定的闭区间，边界转换成 8 位硬件常量。
  def inRange(lo: Int, hi: Int): Bool = {
    (address >= U(lo, 8 bits)) && (address <= U(hi, 8 bits))
  }

  // 活动时序值及设备 ID 只读，提交/触发/取消是写命令。
  // Mux 根据读写方向判断当前地址是否具有相应的权限。
  val readable = (address === 0x00) || (address === 0x01) ||
    inRange(0x10, 0x17) || inRange(0x20, 0x29) || inRange(0x30, 0x3A) ||
    (address === 0x7E) || (address === 0x7F)
  val writable = (address <= U(0x04, 8 bits)) || inRange(0x10, 0x13) ||
    inRange(0x20, 0x29) || inRange(0x30, 0x3A) || (address === 0x7F)
  val badAddress = Mux(write, !writable, !readable)

  // 地址 0x02 的 bit0 写 1 请求提交；仅在采集空闲时接受。
  val commitRequest  = accessFire && write && (address === 2) && writeData(0)
  val commitAccepted = commitRequest && !io.busy
  io.committing := commitAccepted

  // 八、软件触发握手：保持有效直到采集模块真正接收。
  io.softTrigger.valid := triggerPending
  when(io.softTrigger.fire) {
    triggerPending := False
  }

  // 九、寄存器写地址译码：只在请求握手且命令为写时更新相应寄存器。
  when(accessFire && write) {
    switch(address) {
      is(0x00) {
        // 系统控制直接写入，采集和偏置使能随之更新。
        control := writeData
      }
      is(0x01) {
        // W1C（写 1 清除）：写 1 的错误位被清除，写 0 的位保持原值。
        when(writeData(1)) { timeoutSticky := False }
        when(writeData(2)) { captureErrorSticky := False }
        when(writeData(3)) { accessErrorSticky := False }
      }
      is(0x03) {
        // 写 bit0=1 产生挂起的软触发，忙时也可以等待下一次可用机会。
        when(writeData(0)) { triggerPending := True }
      }
      // 时序参数按 16 位无符号周期值写入影子寄存器。
      is(0x10) { integrationShadow := writeData.asUInt }
      is(0x11) { settleShadow := writeData.asUInt }
      is(0x12) { watchdogShadow := writeData.asUInt }
      is(0x13) { resetWidthShadow := writeData.asUInt }
      // 偏置仅取写数据低 10 位；通信测试寄存器接收完整 16 位。
      is(0x30) { globalBiasShadow := writeData(9 downto 0) }
      is(0x7F) { scratch := writeData }
    }

    // 写入对应组的影子增益或偏置：分别截取低 12 位和低 10 位。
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

  // 十、统一提交配置：在同一个系统时钟沿把整套影子值装入活动寄存器。
  when(commitAccepted) {
    integrationActive := integrationShadow
    settleActive      := settleShadow
    watchdogActive    := watchdogShadow
    resetWidthActive  := resetWidthShadow
    gainActive        := gainShadow
    globalBiasActive  := globalBiasShadow
    groupBiasActive   := groupBiasShadow
  }
  // 忙时提交被拒绝，并将访问错误状态置位。
  when(commitRequest && io.busy) {
    accessErrorSticky := True
  }

  // 十一、取消命令和错误记录：向 0x04 写 bit0=1 发出单周期取消脉冲。
  io.cancelPulse := accessFire && write && (address === 4) && writeData(0)

  // 外部错误进入粘滞状态；若新错误与清除命令同拍到达，新错误置位优先。
  when(io.timeout) { timeoutSticky := True }
  when(io.captureError) { captureErrorSticky := True }

  // 协议格式、传输和寄存器访问错误共用状态 bit3，均由写 1 清除。
  when(io.spiError || (accessFire && badAddress)) {
    accessErrorSticky := True
  }

  // 十二、活动配置输出：采集和模拟前端持续读取活动寄存器中的参数。
  io.integrationCycles := integrationActive
  io.settleCycles      := settleActive
  io.watchdogCycles    := watchdogActive
  io.resetWidthCycles  := resetWidthActive
  io.gainMasks         := gainActive
  io.globalBias        := globalBiasActive
  io.groupBias         := groupBiasActive
}
