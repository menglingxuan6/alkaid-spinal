package alkaid

import spinal.core._
import spinal.lib._

// 十组独立的乒乓帧缓存，每组保存两个 12 通道的数据区，共用读写 bank 控制。
// 写入按组并行，完整帧提交后切换写 bank；读出按通道优先、组号次之的顺序进行。
// 读 bank 的最后一个 16 位样本交给组帧器后释放，可再次用于采集。
case class FrameStore() extends Component {
  import AlkaidConfig._

  // 一、采集控制、状态和数据接口
  val io = new Bundle {
    // 新帧预约使用 Event 握手，abort 丢弃当前未完成的采集。
    val start = slave(Event)
    val abort = in Bool()

    // 写帧活动状态、输入顺序错误和两个 bank 均占满的指示。
    val captureActive = out Bool()
    val captureError  = out Bool()
    val bothFull      = out Bool()

    // 十组独立输入和一个按顺序输出 16 位样本的 Stream。
    val groups = Vec(slave(Stream(AdcSample())), GroupCount)
    val sample = master(Stream(FrameSample()))
  }
  noIoPrefix()

  // 二、双缓存管理状态
  // full(0/1) 表示对应 bank 已经保存完整帧，直到整帧读出结束才清除。
  val full      = Vec(Reg(Bool()) init False, 2)
  // False 选择 bank 0，True 选择 bank 1，写和读各维护自己的 bank 选择寄存器。
  val writeBank = Reg(Bool()) init False
  val readBank  = Reg(Bool()) init False
  // capturing 表示已预约写 bank 并正在接收本帧样本。
  val capturing = Reg(Bool()) init False
  // 每组用单独的计数器记录下一个应接收的通道号，计数到 12 时表示本组完成。
  val expectedChannels = Vec(Reg(UInt(log2Up(ChannelsPerGroup + 1) bits)) init 0, GroupCount)

  // 只有当前没有采集、目标写 bank 未满且未取消时，才能接受新的帧预约。
  io.start.ready     := !capturing && !full(writeBank.asUInt) && !io.abort
  io.captureActive   := capturing
  io.bothFull        := full(0) && full(1)

  // 三、十组并行输入：每一位分别表示一组的握手、通道顺序错误或完成状态。
  val accepted = Bits(GroupCount bits)
  val invalid  = Bits(GroupCount bits)
  val done     = Bits(GroupCount bits)

  for (group <- 0 until GroupCount) {
    val input    = io.groups(group)
    val expected = expectedChannels(group)

    // 该组完成（expected=12）后停止接收；未完成时只在写帧活动期间允许握手。
    input.ready := capturing && !io.abort && expected =/= ChannelsPerGroup
    accepted(group) := input.fire
    // 每组必须按照 0→11 顺序送入样本，收到的通道号与预期不符即报错。
    invalid(group)  := input.fire && input.payload.channel =/= expected
    // 已完成的组或在当前拍接收最后一个样本的组，均参与本帧完成判定。
    done(group)     := expected === ChannelsPerGroup ||
      (accepted(group) && expected === ChannelsPerGroup - 1)

    // 新帧预约后通道计数器清零，每次正确接收样本后加一。
    when(io.start.fire) {
      expected := 0
    } elsewhen (accepted(group) && !invalid(group)) {
      expected := expected + 1
    }
  }

  // 四、判定完整帧、停止写帧和切换写 bank。
  // andR 检查十组全部完成，orR 检查是否存在任意错误；取消或错误不会提交当前帧。
  val captureComplete = capturing && done.andR && !invalid.orR && !io.abort
  // 顺序错误寄存一拍后输出，通知采集状态机清理。
  io.captureError := RegNext(invalid.orR) init False

  // 预约成功进入捕获状态，取消、错误或完整帧提交时退出捕获状态。
  when(io.start.fire) {
    capturing := True
  } elsewhen (io.abort || invalid.orR || captureComplete) {
    capturing := False
  }
  // 完整帧提交时切换写 bank，未完成帧错误退出时仍可重新使用原 bank。
  when(captureComplete) {
    writeBank := !writeBank
  }

  // 五、读出顺序及同步 RAM 输出的控制寄存器
  // 先固定通道号，依次遍历 G0～G9；随后通道号加一，最终到达 CH11-G9。
  val readGroup   = Reg(UInt(GroupWidth bits)) init 0
  val readChannel = Reg(UInt(ChannelWidth bits)) init 0
  // RAM 为同步读，sampleValid、sampleLast 和 sampleGroup 保存已发出读请求的结果信息。
  val sampleValid = Reg(Bool()) init False
  val sampleLast  = Reg(Bool()) init False
  val sampleGroup = Reg(UInt(GroupWidth bits)) init 0

  // 当输出寄存器为空或当前样本即将被接收时，才能发出下一次 RAM 读请求。
  val canRead    = !sampleValid || io.sample.ready
  // 当前 bank 必须含一帧完整数据；最后一个样本还在输出时禁止向同一 bank 再读。
  val issueRead  = full(readBank.asUInt) && canRead && !(sampleValid && sampleLast)
  val endOfRow   = readGroup === GroupCount - 1
  val endOfFrame = endOfRow && readChannel === ChannelsPerGroup - 1
  // 只有最后一个样本完成 Stream 握手才释放读 bank，与整帧串行发送完成无关。
  val releaseBank = io.sample.fire && sampleLast

  // 发出读请求后锁存组号和帧末标识，并推进到下一个要读的样本地址。
  // 如果下游暂停，sampleValid 和相关数据保持，读地址不继续推进。
  when(canRead) {
    sampleValid := issueRead
  }
  when(issueRead) {
    sampleLast := endOfFrame
    sampleGroup := readGroup
    when(endOfRow) {
      readGroup := 0
      when(endOfFrame) {
        readChannel := 0
      } otherwise {
        readChannel := readChannel + 1
      }
    } otherwise {
      readGroup := readGroup + 1
    }
  }
  // 当前读 bank 释放后切换到另一块，保持帧的读出顺序。
  when(releaseBank) {
    readBank := !readBank
  }

  // 六、维护每个 bank 的满标志：写完整帧置位，读完最后一个样本清零。
  for (bank <- 0 until 2) {
    when(captureComplete && writeBank.asUInt === bank) {
      full(bank) := True
    } elsewhen (releaseBank && readBank.asUInt === bank) {
      full(bank) := False
    }
  }

  // 七、存储器地址计算和十组 RAM 例化
  // 每组 RAM 有 24 个 16 位存储位置，地址 0～11 属于 bank 0，12～23 属于 bank 1。
  // log2Up 计算所需地址位宽（24 个位置需要 5 位）。
  val addressWidth = log2Up(ChannelsPerGroup * 2)
  // 地址 = 通道号 + 当前 bank 的地址偏移；resize 将通道号扩展到地址位宽。
  val readAddress  = readChannel.resize(addressWidth) +
    Mux(readBank, U(ChannelsPerGroup, addressWidth bits), U(0, addressWidth bits))
  val outputs = Vec(Bits(WordWidth bits), GroupCount)

  for (group <- 0 until GroupCount) {
    // 每组各有一块独立 RAM，支持本组写入和被选中时的同步读取。
    val samples = Mem(Bits(WordWidth bits), ChannelsPerGroup * 2)
    val writeAddress = expectedChannels(group).resize(addressWidth) +
      Mux(writeBank, U(ChannelsPerGroup, addressWidth bits), U(0, addressWidth bits))

    // 按 12 位 ADC + 1 位增益 + 3 位固定 0 拼成 16 位；只写通道号正确的已握手样本。
    samples.write(
      writeAddress,
      io.groups(group).payload.adc ## io.groups(group).payload.gain ##
        B(0, SamplePaddingWidth bits),
      accepted(group) && !invalid(group)
    )
    // readSync 在时钟沿读取；每次读请求只使能当前所选组的 RAM。
    outputs(group) := samples.readSync(readAddress, issueRead && readGroup === group)
  }

  // 八、输出选择：使用已锁存的 sampleGroup 选出对应 RAM 的同步读结果。
  // valid 和 last 与同一个读出的样本保持对齐。
  io.sample.valid        := sampleValid
  io.sample.payload.data := outputs(sampleGroup)
  io.sample.payload.last := sampleLast
}
