package alkaid

import spinal.core._
import spinal.lib._

// 采集控制主状态机：清理、空闲、模拟复位、积分、稳定、转换请求、结果接收。
// 本模块只产生控制时序并把十个转换结果转成交给帧缓存的样本。
case class Acquisition() extends Component {
  import AlkaidConfig._

  // 一、采集控制接口
  val io = new Bundle {
    // 外部/软件触发合并后的 Event 请求、取消信号以及采集总使能。
    val trigger = slave(Event)
    val cancel  = in Bool()
    val enable  = in Bool()

    // 活动配置：各阶段时长均以系统时钟周期为单位，每组增益由 12 位掩码表示。
    val integrationCycles = in UInt(16 bits)
    val settleCycles      = in UInt(16 bits)
    val watchdogCycles    = in UInt(16 bits)
    val resetWidthCycles  = in UInt(16 bits)
    val gainMasks         = in Vec(Bits(ChannelsPerGroup bits), GroupCount)

    // 与帧缓存的控制连接：预约一帧、取消未完成帧、反馈通道顺序错误。
    val captureStart  = master(Event)
    val captureAbort  = out Bool()
    val captureError  = in Bool()

    // 模拟前端的复位、积分、采样保持、MUX 通道选择及公共转换请求。
    val afeReset   = out Bool()
    val integrate  = out Bool()
    val sampleHold = out Bool()
    val scanChannel = out UInt(ChannelWidth bits)
    val convert    = master(Event)

    // 十组独立 ADC 结果流和十组带通道编号、增益的输出样本流。
    val results = Vec(slave(Stream(Bits(AdcWidth bits))), GroupCount)
    val groups  = Vec(master(Stream(AdcSample())), GroupCount)

    // 清理请求/确认、忙状态以及单通道转换超时指示。
    val flush     = out Bool()
    val flushDone = in Bool()
    val busy      = out Bool()
    val timeout   = out Bool()
  }
  noIoPrefix()

  // 二、七个采集状态及主要寄存器
  // SpinalEnum 描述硬件状态编码，采集状态寄存器在复位时进入 Clean。
  object Phase extends SpinalEnum {
    val Clean, Idle, ResetFrontend, Integrate, Settle, Request, Results = newElement()
  }

  val phase = RegInit(Phase.Clean)
  // 每帧触发成功时保存该帧的十组增益配置。
  val gain  = Vec(Reg(Bits(ChannelsPerGroup bits)) init 0, GroupCount)

  // 模拟复位、积分和稳定阶段使用倒计数，通道转换使用超时计数。
  val resetLeft       = Reg(UInt(16 bits)) init 1
  val integrationLeft = Reg(UInt(16 bits)) init 1
  val settleLeft      = Reg(UInt(16 bits)) init 1
  val watchdog        = Reg(UInt(16 bits)) init 1024
  val rowCycles       = Reg(UInt(16 bits)) init 0
  // 当前十组 MUX 共同选择的通道号，范围 0～11。
  val channel         = Reg(UInt(ChannelWidth bits)) init 0

  // 每个通道位置分别记录十组结果是否收到、是否已经交给缓存。
  // samples 暂存各组的 12 位 ADC 结果，允许十组在不同的系统时钟周期返回。
  val received  = Reg(Bits(GroupCount bits)) init 0
  val forwarded = Reg(Bits(GroupCount bits)) init 0
  val samples   = Vec(Reg(Bits(AdcWidth bits)) init 0, GroupCount)

  // 三、状态译码、超时和故障判断
  val idle      = phase === Phase.Idle
  val cleaning  = phase === Phase.Clean
  val active    = !idle && !cleaning
  val requesting = phase === Phase.Request
  val returning  = phase === Phase.Results

  // 超时窗口只覆盖 Request、Results 两个阶段，包括转换握手、等待结果和转发样本。
  val expired = (requesting || returning) && rowCycles === watchdog
  // 缓存报错直接进入清理；活动采集中遇到取消或超时也进入清理。
  val fault   = io.captureError || (active && (io.cancel || expired))
  // 只有空闲、采集使能且没有故障/取消时才允许提出预约缓存请求。
  val mayStart = idle && io.enable && !io.cancel && !io.captureError

  // 四、启动触发与模拟控制输出
  // 触发和缓存预约使用相同的握手条件，触发被接收的同时预约写缓存。
  io.captureStart.valid := mayStart && io.trigger.valid
  io.trigger.ready      := mayStart && io.captureStart.ready
  io.captureAbort       := active && fault

  // 各控制信号由当前状态直接译码，发生故障时立即禁止活动模拟控制。
  io.afeReset   := (phase === Phase.ResetFrontend) && !fault
  io.integrate  := (phase === Phase.Integrate) && !fault
  // 从积分结束到全部通道采样结束期间保持采样保持信号有效。
  io.sampleHold := (phase === Phase.Settle || requesting || returning) && !fault
  io.scanChannel := channel
  io.convert.valid := requesting && !fault
  io.flush        := cleaning
  io.busy         := !idle
  // 超时条件经过一拍寄存后输出；取消或缓存错误优先，避免把它们同时记录为超时。
  io.timeout      := RegNext(expired && !io.cancel && !io.captureError) init False

  // 五、十组 ADC 并行接收和样本转发
  // rowDone 的每一位表示对应组的当前样本已经写入缓存（含本拍新完成的握手）。
  val rowDone = Bits(GroupCount bits)
  for (group <- 0 until GroupCount) {
    val result = io.results(group)
    val sample = io.groups(group)

    // 仅在帧触发实际被接受时保存增益配置，供该帧后续所有样本使用。
    when(io.trigger.fire) {
      gain(group) := io.gainMasks(group)
    }

    // 当前组还没收到结果时才返回 ready，防止同一通道被重复接收。
    result.ready := returning && !received(group) && !fault
    // 已收到但尚未转发时，持续向本组缓存发送有效样本，直到缓存接受。
    sample.valid := returning && received(group) && !forwarded(group) && !fault
    sample.payload.channel := channel
    sample.payload.adc     := samples(group)
    // 根据当前通道号选择该组增益掩码中的对应位。
    sample.payload.gain    := gain(group)(channel)
    rowDone(group) := forwarded(group) || sample.fire

    // 新一轮公共 ADC 转换请求被接受后，清除十组当前行的接收和转发标志。
    when(io.convert.fire) {
      received(group)  := False
      forwarded(group) := False
    } otherwise {
      when(result.fire) {
        // ADC 握手成功时锁存结果，下一阶段可转发给缓存。
        received(group) := True
        samples(group)  := result.payload
      }
      when(sample.fire) {
        // 缓存握手成功后记录已经转发，等待其他组完成。
        forwarded(group) := True
      }
    }
  }

  // 六、主状态机：故障处理优先于正常采集流程。
  when(fault) {
    phase := Phase.Clean
  } otherwise {
    switch(phase) {
      is(Phase.Clean) {
        // 清理状态：等待模拟/ADC 适配器确认旧结果已经清理，再进入空闲。
        when(io.flushDone) {
          phase := Phase.Idle
        }
      }
      is(Phase.Idle) {
        // 空闲状态：触发和缓存预约成功后，从第 0 通道开始并装载本次时序参数。
        when(io.trigger.fire) {
          channel := 0
          // 将配置为 0 的周期数按 1 个时钟周期处理，避免倒计数下溢。
          resetLeft := Mux(io.resetWidthCycles === 0, U(1, 16 bits), io.resetWidthCycles)
          integrationLeft := Mux(io.integrationCycles === 0, U(1, 16 bits), io.integrationCycles)
          watchdog := Mux(io.watchdogCycles === 0, U(1, 16 bits), io.watchdogCycles)
          phase := Phase.ResetFrontend
        }
      }
      is(Phase.ResetFrontend) {
        // 模拟复位状态：复位倒计数结束后进入积分状态。
        when(resetLeft === 1) {
          phase := Phase.Integrate
        } otherwise {
          resetLeft := resetLeft - 1
        }
      }
      is(Phase.Integrate) {
        // 积分状态：积分时长结束后，装载稳定等待时间并进入 Settle。
        when(integrationLeft === 1) {
          settleLeft := Mux(io.settleCycles === 0, U(1, 16 bits), io.settleCycles)
          phase := Phase.Settle
        } otherwise {
          integrationLeft := integrationLeft - 1
        }
      }
      is(Phase.Settle) {
        // MUX 稳定状态：等待模拟电压稳定，结束时清零当前通道超时计数器。
        when(settleLeft === 1) {
          rowCycles := 0
          phase := Phase.Request
        } otherwise {
          settleLeft := settleLeft - 1
        }
      }
      is(Phase.Request) {
        // 转换请求状态：开始累计超时周期，保持 convert.valid 直到转换请求被接受。
        rowCycles := rowCycles + 1
        when(io.convert.fire) {
          phase := Phase.Results
        }
      }
      is(Phase.Results) {
        // 结果接收状态：继续超时计数，直到十组结果全部转发给缓存。
        rowCycles := rowCycles + 1
        // andR 对十组完成标志做与归约，最后一组在当前拍完成也可以推进状态。
        when(rowDone.andR) {
          // 第 11 通道结束意味着整帧采集完成；否则通道加一并重新等待 MUX 稳定。
          when(channel === ChannelsPerGroup - 1) {
            phase := Phase.Idle
          } otherwise {
            channel := channel + 1
            settleLeft := Mux(io.settleCycles === 0, U(1, 16 bits), io.settleCycles)
            phase := Phase.Settle
          }
        }
      }
    }
  }
}
