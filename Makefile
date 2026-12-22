SBT       ?= sbt
VERILATOR ?= verilator
YOSYS     ?= yosys

# 本机默认的 macOS 27 SDK 与当前链接器不兼容；仅在仿真构建时回退到 26.5 SDK。
SIM_SDKROOT ?= $(shell if [ -d /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk ]; then printf '%s' /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk; else xcrun --show-sdk-path 2>/dev/null; fi)

RTL_FILES := $(shell tr '\n' ' ' < rtl/AlkaidChipTop.lst)
SIM_FLAGS := --binary --timing --Wno-PINMISSING --Wno-UNUSEDSIGNAL \
	--Wno-PINCONNECTEMPTY --Wno-BLKSEQ --Wno-DECLFILENAME

EXTRA_TESTS := tb_encoder_sweep tb_spi_edges tb_spi_transport tb_acquisition tb_frame_store tb_stream

.PHONY: compile gen lint synth test clean reference $(EXTRA_TESTS) generic gate formal verify dc-check dc

compile:
	$(SBT) -batch compile

gen:
	$(SBT) -batch 'runMain alkaid.AlkaidMain'

lint:
	SDKROOT="$(SIM_SDKROOT)" $(VERILATOR) --lint-only -Wall \
		-Wno-UNUSEDSIGNAL --top-module AlkaidChipTop -Irtl $(RTL_FILES)

synth:
	$(YOSYS) -q -p "read_verilog $(RTL_FILES); hierarchy -check -top AlkaidChipTop; proc; check -assert; scc -expect 0"

generic:
	@mkdir -p build
	$(YOSYS) -l build/generic.log -q -p "read_verilog $(RTL_FILES); synth -top AlkaidChipTop; check -assert; stat; write_verilog -noattr build/generic.v"

gate: generic
	SDKROOT="$(SIM_SDKROOT)" $(VERILATOR) $(SIM_FLAGS) -Wno-TIMESCALEMOD \
		--top-module tb_top_serial --Mdir build/gate -o Vgate build/generic.v sim/tb_top_serial.sv
	./build/gate/Vgate

formal:
	@mkdir -p build
	$(YOSYS) -q -l build/serializer_sat.log -p "read_verilog -sv rtl/Serializer20.v sim/serializer_properties.sv; prep -top serializer_properties -flatten; sat -seq 44 -set-at 1 reset 1 -prove-skip 1 -prove mismatch 0 -verify -timeout 45"

verify: lint synth test gate formal

dc-check:
	tclsh asic/prepare_dc.tcl

dc:
	tclsh asic/prepare_dc.tcl --run

reference:
	python3 sim/reference.py

$(EXTRA_TESTS): reference
	SDKROOT="$(SIM_SDKROOT)" $(VERILATOR) $(SIM_FLAGS) --top-module $@ \
		--Mdir build/$@ -o Vtest $(RTL_FILES) sim/$@.sv
	./build/$@/Vtest

test: $(EXTRA_TESTS)
	@mkdir -p build
	SDKROOT="$(SIM_SDKROOT)" $(VERILATOR) $(SIM_FLAGS) \
		--top-module tb_line_encoder --Mdir build/tb_line_encoder -o Vline \
		rtl/LineEncoder.v sim/tb_line_encoder.sv
	./build/tb_line_encoder/Vline
	SDKROOT="$(SIM_SDKROOT)" $(VERILATOR) $(SIM_FLAGS) \
		--top-module tb_packet_framer --Mdir build/tb_packet_framer -o Vframer \
		rtl/PacketFramer.v sim/tb_packet_framer.sv
	./build/tb_packet_framer/Vframer
	SDKROOT="$(SIM_SDKROOT)" $(VERILATOR) $(SIM_FLAGS) \
		--top-module tb_spi_top --Mdir build/tb_spi_top -o Vspi \
		$(RTL_FILES) sim/tb_spi_top.sv
	./build/tb_spi_top/Vspi
	SDKROOT="$(SIM_SDKROOT)" $(VERILATOR) $(SIM_FLAGS) \
		--top-module tb_serial_link --Mdir build/tb_serial_link -o Vserial \
		rtl/LinkTx.v rtl/LineEncoder.v rtl/StreamFifoCC.v \
		rtl/BufferCC_3.v rtl/BufferCC_4.v rtl/Serializer20.v sim/tb_serial_link.sv
	./build/tb_serial_link/Vserial
	SDKROOT="$(SIM_SDKROOT)" $(VERILATOR) $(SIM_FLAGS) \
		--top-module tb_top_serial --Mdir build/tb_top_serial -o Vtop \
		$(RTL_FILES) sim/tb_top_serial.sv
	./build/tb_top_serial/Vtop

clean:
	rm -rf build
