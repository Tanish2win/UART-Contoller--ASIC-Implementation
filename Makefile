IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys

.PHONY: sim synth clean

sim:
	$(IVERILOG) -g2012 -s tb_uart_controller -o build_uart_sim rtl/uart_controller.v tb/tb_uart_controller.v
	$(VVP) build_uart_sim

synth:
	mkdir -p reports
	$(YOSYS) -s scripts/synth.ys

clean:
	rm -f build_uart_sim uart_controller.vcd
	rm -f reports/uart_controller_synth.v reports/uart_controller_synth.json
	rm -f reports/uart_controller_floorplan.def reports/uart_controller_floorplan.odb
