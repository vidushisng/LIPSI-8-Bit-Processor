## Basys3 constraints for basys3_top
## Ports: clk, rst (W19), ip[7:0] (SW0-SW7), op[7:0] (LD0-LD7),
##        seg[6:0], an[3:0], dp (7-segment display)

## Clock signal
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]
 
## Switches
set_property PACKAGE_PIN V17 [get_ports {ip[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {ip[0]}]
set_property PACKAGE_PIN V16 [get_ports {ip[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {ip[1]}]
set_property PACKAGE_PIN W16 [get_ports {ip[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {ip[2]}]
set_property PACKAGE_PIN W17 [get_ports {ip[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {ip[3]}]
set_property PACKAGE_PIN W15 [get_ports {ip[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {ip[4]}]
set_property PACKAGE_PIN V15 [get_ports {ip[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {ip[5]}]
set_property PACKAGE_PIN W14 [get_ports {ip[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {ip[6]}]
set_property PACKAGE_PIN W13 [get_ports {ip[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {ip[7]}]


## LEDs
set_property PACKAGE_PIN U16 [get_ports {op[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {op[0]}]
set_property PACKAGE_PIN E19 [get_ports {op[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {op[1]}]
set_property PACKAGE_PIN U19 [get_ports {op[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {op[2]}]
set_property PACKAGE_PIN V19 [get_ports {op[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {op[3]}]
set_property PACKAGE_PIN W18 [get_ports {op[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {op[4]}]
set_property PACKAGE_PIN U15 [get_ports {op[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {op[5]}]
set_property PACKAGE_PIN U14 [get_ports {op[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {op[6]}]
set_property PACKAGE_PIN V14 [get_ports {op[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {op[7]}]
	
	
##7 segment display
set_property PACKAGE_PIN W7 [get_ports {seg[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[0]}]
set_property PACKAGE_PIN W6 [get_ports {seg[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[1]}]
set_property PACKAGE_PIN U8 [get_ports {seg[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[2]}]
set_property PACKAGE_PIN V8 [get_ports {seg[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[3]}]
set_property PACKAGE_PIN U5 [get_ports {seg[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[4]}]
set_property PACKAGE_PIN V5 [get_ports {seg[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[5]}]
set_property PACKAGE_PIN U7 [get_ports {seg[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[6]}]

set_property PACKAGE_PIN V7 [get_ports dp]
set_property IOSTANDARD LVCMOS33 [get_ports dp]

set_property PACKAGE_PIN U2 [get_ports {an[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[0]}]
set_property PACKAGE_PIN U4 [get_ports {an[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[1]}]
set_property PACKAGE_PIN V4 [get_ports {an[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[2]}]
set_property PACKAGE_PIN W4 [get_ports {an[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[3]}]


##Buttons
set_property PACKAGE_PIN W19 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]

