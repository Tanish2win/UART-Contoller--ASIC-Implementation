# Starter OpenROAD floorplan script.
# Required environment variables:
#   LIB_FILES : space-separated Liberty file(s)
#   TECH_LEF  : technology LEF path
#   SC_LEF    : standard-cell LEF path
#   NETLIST   : synthesized, technology-mapped Verilog netlist
#   SDC       : timing constraints path

foreach var {LIB_FILES TECH_LEF SC_LEF NETLIST SDC} {
    if {![info exists ::env($var)]} {
        error "Environment variable $var is required"
    }
}

foreach lib $::env(LIB_FILES) {
    read_liberty $lib
}
read_lef $::env(TECH_LEF)
read_lef $::env(SC_LEF)
read_verilog $::env(NETLIST)
link_design uart_controller
read_sdc $::env(SDC)

# Starter die/core dimensions in microns; adjust after examining cell area.
initialize_floorplan \
    -die_area  {0 0 500 500} \
    -core_area {20 20 480 480} \
    -site unithd

# The exact site name can differ between PDK releases.
# If initialize_floorplan reports an unknown site, inspect the technology LEF
# and replace "unithd" with the site defined by that LEF.
place_pins -hor_layers met1 -ver_layers met2
write_def reports/uart_controller_floorplan.def
write_db reports/uart_controller_floorplan.odb
