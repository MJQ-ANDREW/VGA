create_clock -add -name clk_pin -period 10.00 -waveform {0 5} [get_ports { clk }]
set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports { clk }]

set_property -dict { PACKAGE_PIN C4  IOSTANDARD LVCMOS33 } [get_ports { RsRx }]; 
set_property -dict { PACKAGE_PIN D4   IOSTANDARD LVCMOS33 } [get_ports { RsTx }];


set_property -dict {PACKAGE_PIN A3 IOSTANDARD LVCMOS33} [get_ports { vgaRed[0] }];
set_property -dict {PACKAGE_PIN B4 IOSTANDARD LVCMOS33} [get_ports { vgaRed[1] }]; 
set_property -dict {PACKAGE_PIN C5 IOSTANDARD LVCMOS33} [get_ports { vgaRed[2] }];
set_property -dict {PACKAGE_PIN A4 IOSTANDARD LVCMOS33} [get_ports { vgaRed[3] }]; 
set_property -dict {PACKAGE_PIN C6 IOSTANDARD LVCMOS33} [get_ports { vgaGreen[0] }]; 
set_property -dict {PACKAGE_PIN A5 IOSTANDARD LVCMOS33} [get_ports { vgaGreen[1] }]; 
set_property -dict {PACKAGE_PIN B6 IOSTANDARD LVCMOS33} [get_ports { vgaGreen[2] }]; 
set_property -dict {PACKAGE_PIN A6 IOSTANDARD LVCMOS33} [get_ports { vgaGreen[3] }]; 
set_property -dict {PACKAGE_PIN B7 IOSTANDARD LVCMOS33} [get_ports { vgaBlue[0] }]; 
set_property -dict {PACKAGE_PIN C7 IOSTANDARD LVCMOS33} [get_ports { vgaBlue[1] }]; 
set_property -dict {PACKAGE_PIN D7 IOSTANDARD LVCMOS33} [get_ports { vgaBlue[2] }]; 
set_property -dict {PACKAGE_PIN D8 IOSTANDARD LVCMOS33} [get_ports { vgaBlue[3] }]; 
set_property -dict {PACKAGE_PIN B11   IOSTANDARD LVCMOS33} [get_ports { Hsync }]; 
set_property -dict {PACKAGE_PIN B12   IOSTANDARD LVCMOS33} [get_ports { Vsync }];
