############################################################
## CLOCK - 100 MHz
############################################################

set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } \
[get_ports { CLK100MHZ }]

create_clock -add -name sys_clk_pin \
-period 10.00 \
-waveform {0 5} \
[get_ports { CLK100MHZ }]


############################################################
## CONTROL SWITCHES
##
## SW2 = S1
## SW1 = S0
## SW0 = Cin
############################################################

## SW0 = Cin
set_property -dict { PACKAGE_PIN J15 IOSTANDARD LVCMOS33 } \
[get_ports { SW[0] }]

## SW1 = S0
set_property -dict { PACKAGE_PIN L16 IOSTANDARD LVCMOS33 } \
[get_ports { SW[1] }]

## SW2 = S1
set_property -dict { PACKAGE_PIN M13 IOSTANDARD LVCMOS33 } \
[get_ports { SW[2] }]


############################################################
## PUSH BUTTONS
############################################################

## BTNC = NEXT / STEP
set_property -dict { PACKAGE_PIN N17 IOSTANDARD LVCMOS33 } \
[get_ports { BTNC }]

## BTND = RESET
set_property -dict { PACKAGE_PIN P18 IOSTANDARD LVCMOS33 } \
[get_ports { BTND }]

## BTNL = PAUSE / CONTINUE
set_property -dict { PACKAGE_PIN P17 IOSTANDARD LVCMOS33 } \
[get_ports { BTNL }]


############################################################
## CARRY-OUT LEDs
############################################################

## LED0 = Cout from ALU1
set_property -dict { PACKAGE_PIN H17 IOSTANDARD LVCMOS33 } \
[get_ports { LED[0] }]

## LED1 = Cout from ALU2
set_property -dict { PACKAGE_PIN K15 IOSTANDARD LVCMOS33 } \
[get_ports { LED[1] }]


############################################################
## 7-SEGMENT DISPLAY
##
## IMPORTANT:
## Our VHDL decoder uses:
##
## SEG(6) = segment A
## SEG(5) = segment B
## SEG(4) = segment C
## SEG(3) = segment D
## SEG(2) = segment E
## SEG(1) = segment F
## SEG(0) = segment G
##
## This is why the Digilent pins appear reversed compared
## with the standard master XDC SEG numbering.
############################################################

## Segment A
set_property -dict { PACKAGE_PIN T10 IOSTANDARD LVCMOS33 } \
[get_ports { SEG[6] }]

## Segment B
set_property -dict { PACKAGE_PIN R10 IOSTANDARD LVCMOS33 } \
[get_ports { SEG[5] }]

## Segment C
set_property -dict { PACKAGE_PIN K16 IOSTANDARD LVCMOS33 } \
[get_ports { SEG[4] }]

## Segment D
set_property -dict { PACKAGE_PIN K13 IOSTANDARD LVCMOS33 } \
[get_ports { SEG[3] }]

## Segment E
set_property -dict { PACKAGE_PIN P15 IOSTANDARD LVCMOS33 } \
[get_ports { SEG[2] }]

## Segment F
set_property -dict { PACKAGE_PIN T11 IOSTANDARD LVCMOS33 } \
[get_ports { SEG[1] }]

## Segment G
set_property -dict { PACKAGE_PIN L18 IOSTANDARD LVCMOS33 } \
[get_ports { SEG[0] }]


############################################################
## DECIMAL POINT
############################################################

set_property -dict { PACKAGE_PIN H15 IOSTANDARD LVCMOS33 } \
[get_ports { DP }]


############################################################
## 7-SEGMENT ANODES
##
## Our display:
##
## AN3 = Instruction
## AN2 = Address
## AN1 = ALU1 Result
## AN0 = ALU2 Result
############################################################

## AN0 = ALU2 result
set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 } \
[get_ports { AN[0] }]

## AN1 = ALU1 result
set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 } \
[get_ports { AN[1] }]

## AN2 = Address
set_property -dict { PACKAGE_PIN T9 IOSTANDARD LVCMOS33 } \
[get_ports { AN[2] }]

## AN3 = Instruction
set_property -dict { PACKAGE_PIN J14 IOSTANDARD LVCMOS33 } \
[get_ports { AN[3] }]

## Unused display digit
set_property -dict { PACKAGE_PIN P14 IOSTANDARD LVCMOS33 } \
[get_ports { AN[4] }]

## Unused display digit
set_property -dict { PACKAGE_PIN T14 IOSTANDARD LVCMOS33 } \
[get_ports { AN[5] }]

## Unused display digit
set_property -dict { PACKAGE_PIN K2 IOSTANDARD LVCMOS33 } \
[get_ports { AN[6] }]

## Unused display digit
set_property -dict { PACKAGE_PIN U13 IOSTANDARD LVCMOS33 } \
[get_ports { AN[7] }]
