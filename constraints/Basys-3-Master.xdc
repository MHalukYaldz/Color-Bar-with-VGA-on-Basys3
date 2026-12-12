## Saat (100 MHz)
set_property PACKAGE_PIN W5     [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
#create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]
#create_clock -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

#set_input_jitter [get_clocks sys_clk_pin] 0.100

## Reset (Merkez buton - btnC)
set_property PACKAGE_PIN U18    [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

## VGA Hsync ve Vsync
set_property PACKAGE_PIN P19    [get_ports vga_hs]
set_property IOSTANDARD LVCMOS33 [get_ports vga_hs]
set_property PACKAGE_PIN R19    [get_ports vga_vs]
set_property IOSTANDARD LVCMOS33 [get_ports vga_vs]

## VGA Red [3:0]
set_property PACKAGE_PIN G19    [get_ports {vga_r[0]}]
set_property PACKAGE_PIN H19    [get_ports {vga_r[1]}]
set_property PACKAGE_PIN J19    [get_ports {vga_r[2]}]
set_property PACKAGE_PIN N19    [get_ports {vga_r[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_r[*]}]

## VGA Green [3:0]
set_property PACKAGE_PIN J17    [get_ports {vga_g[0]}]
set_property PACKAGE_PIN H17    [get_ports {vga_g[1]}]
set_property PACKAGE_PIN G17    [get_ports {vga_g[2]}]
set_property PACKAGE_PIN D17    [get_ports {vga_g[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_g[*]}]

## VGA Blue [3:0]
set_property PACKAGE_PIN N18    [get_ports {vga_b[0]}]
set_property PACKAGE_PIN L18    [get_ports {vga_b[1]}]
set_property PACKAGE_PIN K18    [get_ports {vga_b[2]}]
set_property PACKAGE_PIN J18    [get_ports {vga_b[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_b[*]}]

## Configuration options, can be used for all designs
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]

## SPI configuration mode options for QSPI boot, can be used for all designs
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 33 [current_design]
set_property CONFIG_MODE SPIx4 [current_design]
