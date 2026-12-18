# 50 MHz input clock: 20 ns period.
create_clock -name core_clk -period 20.000 [get_ports clk]

# Illustrative external delays. Replace with interface-specific values
# before signoff. The asynchronous serial RX input is synchronized in RTL.
set_input_delay  2.000 -clock core_clk [get_ports {rst tx_start tx_data[*] rx}]
set_output_delay 2.000 -clock core_clk [get_ports {tx tx_done rx_data[*] rx_done}]

# Reset is asynchronous; exclude it from ordinary synchronous timing paths.
set_false_path -from [get_ports rst]
