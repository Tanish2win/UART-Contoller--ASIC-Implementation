# OpenROAD-flow-scripts design configuration for Sky130HD.
# Copy this file to flow/designs/sky130hd/uart_controller/config.mk.
export DESIGN_NAME = uart_controller
export PLATFORM    = sky130hd

export VERILOG_FILES = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NAME)/rtl/uart_controller.v
export SDC_FILE      = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NAME)/constraints/uart_controller.sdc

export CLOCK_PORT = clk
export CLOCK_PERIOD = 20.0

# Initial floorplan settings; tune after synthesis and floorplan review.
export CORE_UTILIZATION = 30
export PLACE_DENSITY = 0.50
export DIE_AREA  = 0 0 500 500
export CORE_AREA = 20 20 480 480
