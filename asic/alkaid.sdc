# ALKAID 双时钟综合起点。周期单位为 ns，使用 60 MHz 系统时钟和 512 MHz 串行位时钟。
# 两个复位均为同步高有效，保留复位路径分析。SPI 引脚由系统时钟采样。
create_clock -name sys_clk -period 16.666666 [get_ports clk]
create_clock -name tx_bit_clk -period 1.953125 [get_ports txClk]

# 正式约束文件应给出 I/O 延迟、抖动、负载、SPI 首级同步器、FIFO Gray 总线偏斜上限。
# 未确认目标库时保留跨域路径可见性，避免全域 false path 掩盖实际问题。
if {[info exists ::env(ALKAID_INTERFACE_SDC)] && $::env(ALKAID_INTERFACE_SDC) ne ""} {
    source $::env(ALKAID_INTERFACE_SDC)
} else {
    puts "ALKAID: core clocks only. IO and CDC constraints are pending; preliminary synthesis only."
}
