package alkaid

import spinal.core._
import spinal.lib._

// 采集控制主状态机：清理、空闲、模拟复位、积分、稳定、转换请求、结果接收。
// 本模块只产生控制时序并把十个转换结果转成交给帧缓存的样本。
case class Acquisition() extends Component {
  import AlkaidConfig._

  val io = new Bundle {
    val trigger = slave(Event)
    val cancel  = in Bool()
    val enable  = in Bool()

    val integrationCycles = in UInt(16 bits)
    val settleCycles      = in UInt(16 bits)
    val watchdogCycles    = in UInt(16 bits)
    val resetWidthCycles  = in UInt(16 bits)
    val gainMasks         = in Vec(Bits(ChannelsPerGroup bits), GroupCount)

    val captureStart  = master(Event)
    val captureAbort  = out Bool()
    val captureError  = in Bool()

    val afeReset   = out Bool()
    val integrate  = out Bool()
    val sampleHold = out Bool()
    val scanChannel = out UInt(ChannelWidth bits)
    val convert    = master(Event)

    val results = Vec(slave(Stream(Bits(AdcWidth bits))), GroupCount)
    val groups  = Vec(master(Stream(AdcSample())), GroupCount)

    val flush     = out Bool()
    val flushDone = in Bool()
    val busy      = out Bool()
    val timeout   = out Bool()
  }
  noIoPrefix()

  object Phase extends SpinalEnum {
    val Clean, Idle, ResetFrontend, Integrate, Settle, Request, Results = newElement()
  }

  val phase = RegInit(Phase.Clean)
  val gain  = Vec(Reg(Bits(ChannelsPerGroup bits)) init 0, GroupCount)

  val resetLeft       = Reg(UInt(16 bits)) init 1
  val integrationLeft = Reg(UInt(16 bits)) init 1
  val settleLeft      = Reg(UInt(16 bits)) init 1
  val watchdog        = Reg(UInt(16 bits)) init 1024
  val rowCycles       = Reg(UInt(16 bits)) init 0
  val channel         = Reg(UInt(ChannelWidth bits)) init 0

  val received  = Reg(Bits(GroupCount bits)) init 0
  val forwarded = Reg(Bits(GroupCount bits)) init 0
  val samples   = Vec(Reg(Bits(AdcWidth bits)) init 0, GroupCount)

  val idle      = phase === Phase.Idle
  val cleaning  = phase === Phase.Clean
  val active    = !idle && !cleaning
  val requesting = phase === Phase.Request
  val returning  = phase === Phase.Results

  val expired = (requesting || returning) && rowCycles === watchdog
  val fault   = io.captureError || (active && (io.cancel || expired))
  val mayStart = idle && io.enable && !io.cancel && !io.captureError

  io.captureStart.valid := mayStart && io.trigger.valid
  io.trigger.ready      := mayStart && io.captureStart.ready
  io.captureAbort       := active && fault

  io.afeReset   := (phase === Phase.ResetFrontend) && !fault
  io.integrate  := (phase === Phase.Integrate) && !fault
  io.sampleHold := (phase === Phase.Settle || requesting || returning) && !fault
  io.scanChannel := channel
  io.convert.valid := requesting && !fault
  io.flush        := cleaning
  io.busy         := !idle
  io.timeout      := RegNext(expired && !io.cancel && !io.captureError) init False

  val rowDone = Bits(GroupCount bits)
  for (group <- 0 until GroupCount) {
    val result = io.results(group)
    val sample = io.groups(group)

    when(io.trigger.fire) {
      gain(group) := io.gainMasks(group)
    }

    result.ready := returning && !received(group) && !fault
    sample.valid := returning && received(group) && !forwarded(group) && !fault
    sample.payload.channel := channel
    sample.payload.adc     := samples(group)
    sample.payload.gain    := gain(group)(channel)
    rowDone(group) := forwarded(group) || sample.fire

    when(io.convert.fire) {
      received(group)  := False
      forwarded(group) := False
    } otherwise {
      when(result.fire) {
        received(group) := True
        samples(group)  := result.payload
      }
      when(sample.fire) {
        forwarded(group) := True
      }
    }
  }

  when(fault) {
    phase := Phase.Clean
  } otherwise {
    switch(phase) {
      is(Phase.Clean) {
        when(io.flushDone) {
          phase := Phase.Idle
        }
      }
      is(Phase.Idle) {
        when(io.trigger.fire) {
          channel := 0
          resetLeft := Mux(io.resetWidthCycles === 0, U(1, 16 bits), io.resetWidthCycles)
          integrationLeft := Mux(io.integrationCycles === 0, U(1, 16 bits), io.integrationCycles)
          watchdog := Mux(io.watchdogCycles === 0, U(1, 16 bits), io.watchdogCycles)
          phase := Phase.ResetFrontend
        }
      }
      is(Phase.ResetFrontend) {
        when(resetLeft === 1) {
          phase := Phase.Integrate
        } otherwise {
          resetLeft := resetLeft - 1
        }
      }
      is(Phase.Integrate) {
        when(integrationLeft === 1) {
          settleLeft := Mux(io.settleCycles === 0, U(1, 16 bits), io.settleCycles)
          phase := Phase.Settle
        } otherwise {
          integrationLeft := integrationLeft - 1
        }
      }
      is(Phase.Settle) {
        when(settleLeft === 1) {
          rowCycles := 0
          phase := Phase.Request
        } otherwise {
          settleLeft := settleLeft - 1
        }
      }
      is(Phase.Request) {
        rowCycles := rowCycles + 1
        when(io.convert.fire) {
          phase := Phase.Results
        }
      }
      is(Phase.Results) {
        rowCycles := rowCycles + 1
        when(rowDone.andR) {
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
