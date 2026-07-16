# Clock and Reset
set_property PACKAGE_PIN W5 [get_ports clk]       
set_property IOSTANDARD LVCMOS33 [get_ports clk]

set_property PACKAGE_PIN U18 [get_ports rst]      
set_property IOSTANDARD LVCMOS33 [get_ports rst]

# Emergency Switches (Slide Switches)
set_property PACKAGE_PIN V17 [get_ports emg_ns]   
set_property IOSTANDARD LVCMOS33 [get_ports emg_ns]

set_property PACKAGE_PIN V16 [get_ports emg_ew]   
set_property IOSTANDARD LVCMOS33 [get_ports emg_ew]

# North-South Traffic Lights (LEDs)
set_property PACKAGE_PIN U16 [get_ports ns_g]     
set_property IOSTANDARD LVCMOS33 [get_ports ns_g]

set_property PACKAGE_PIN E19 [get_ports ns_y]     
set_property IOSTANDARD LVCMOS33 [get_ports ns_y]

set_property PACKAGE_PIN U19 [get_ports ns_r]     
set_property IOSTANDARD LVCMOS33 [get_ports ns_r]

# East-West Traffic Lights (LEDs)
set_property PACKAGE_PIN V19 [get_ports ew_g]     
set_property IOSTANDARD LVCMOS33 [get_ports ew_g]

set_property PACKAGE_PIN W18 [get_ports ew_y]     
set_property IOSTANDARD LVCMOS33 [get_ports ew_y]

set_property PACKAGE_PIN U15 [get_ports ew_r]     
set_property IOSTANDARD LVCMOS33 [get_ports ew_r]