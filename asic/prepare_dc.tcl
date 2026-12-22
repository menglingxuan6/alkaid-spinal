# 在 Tcl 中准备真实数字顶层，并复用上级工程已有的 DC 三阶段流程。
# 默认仅检查输入；显式指定 --run 时才启动 dc_shell。
set project [file normalize [file join [file dirname [info script]] ..]]
set root [file dirname $project]
set list_file [open [file join $project rtl AlkaidChipTop.lst] r]
set files {}
while {[gets $list_file name] >= 0} {
    if {[string trim $name] eq ""} {continue}
    set path [file normalize [file join $project [string trim $name]]]
    if {![file readable $path]} {error "Missing RTL: $path"}
    lappend files $path
}
close $list_file
if {[llength $files] == 0} {error "Empty RTL list"}
set env(ALKAID_RTL_LIST) [join $files :]
set env(ALKAID_SDC_FILE) [file join $project asic alkaid.sdc]
set env(DESIGN) AlkaidChipTop
set env(RTL_FORMAT) verilog
set env(PORT_CLK) clk
set env(PORT_RST) reset
if {[info exists env(ALKAID_INTERFACE_SDC)] && $env(ALKAID_INTERFACE_SDC) ne ""} {
    set env(ALKAID_INTERFACE_SDC) [file normalize $env(ALKAID_INTERFACE_SDC)]
    if {![file readable $env(ALKAID_INTERFACE_SDC)]} {error "Missing interface constraints"}
}
source [file join $root script path.tcl]
source [file join $SCRIPT_DIR tech.tcl]
source [file join $SCRIPT_DIR design.tcl]
if {![file readable $SDC_FILE] || $RTL_LIST ne $files} {error "Invalid DC inputs"}
puts "DC INPUT: $DESIGN, [llength $files] Verilog files, $SDC_FILE"
set missing 0
foreach key {DB_STD_RVT_SS DB_STD_LVT_SS DB_STD_RVT_FF DB_STD_LVT_FF
             DB_MEM_M1024_SS DB_MEM_M0256_SS DB_MEM_M1024_FF DB_MEM_M0256_FF} {
    set path [file normalize [set $key]]
    set env($key) $path
    if {![file isfile $path] || ![file readable $path] || [file size $path] == 0} {
        puts "MISSING: $key ($path)"
        incr missing
    }
}
if {[auto_execok dc_shell] eq ""} {
    puts "MISSING: dc_shell"
    incr missing
}
if {$missing} {puts stderr "DC not ready: $missing prerequisites missing"; exit 1}
puts "DC prerequisites present"
if {$argv eq "--run"} {
    exec make -C $root dc >@stdout 2>@stderr
}
