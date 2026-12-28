################################################################################
# dab_4_0_5 carrier, K26 SOM (xck26-sfvc784-2LV-c): PL pin constraints
#
# Source: claude/vivado-pin-crosscheck.md
#   FPGA ball -> SOM240 pin from AMD board file k26c/1.4/part0_pins.xml
#   SOM240 pin -> carrier net from dab_4_0_5.net (J3 = SOM240_1, J4 = SOM240_2)
#
# Comment format on each pin: <carrier ref.pin>  <som240 name>  <carrier net> -> <destination>
#
# I/O banks:
#   HD banks (HDA/HDB/HDC) have VCCO = PL_3V3 -> LVCMOS33
#   HP banks (HPA/HPB)     have VCCO = PL_1V8 -> LVCMOS18
#
# Every active constraint below matches a port of kria_bd (dab_bd.tcl). The
# 25 MHz clock and J5 sections are commented out until you add those ports.
################################################################################

set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]


################################################################################
# PL clocks: 25 MHz from Y4 through NB3V1104 buffer U18 (1.8 V, HP banks)
# Not used by kria_bd yet; uncomment when you add clk25_a / clk25_b ports.
################################################################################

# J3.A06  som240_1_a6   HPA_CLK0P_CLK -> U18 Q0 via R195/R83
# set_property PACKAGE_PIN C3 [get_ports {clk25_a}]
# set_property IOSTANDARD LVCMOS18 [get_ports {clk25_a}]
# create_clock -period 40.000 -name clk25_a [get_ports {clk25_a}]

# J4.D18  som240_2_d18  HPB_CLK0P_CLK -> U18 Q1 via R100/R84
# set_property PACKAGE_PIN L3 [get_ports {clk25_b}]
# set_property IOSTANDARD LVCMOS18 [get_ports {clk25_b}]
# create_clock -period 40.000 -name clk25_b [get_ports {clk25_b}]


################################################################################
# AD1939 codec (U25): ADC serial port
# The bit-clock and frame-clock directions depend on whether the codec is set
# up (over SPI) as clock master or slave. AD1939 MCLK comes from its own
# 12.288 MHz source (Y6) and is not routed to the FPGA.
################################################################################

# J4.B53  som240_2_b53  ABCLK   -> U25.28 ABCLK  (via R182 33R)
set_property PACKAGE_PIN AB13 [get_ports {codec_abclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_abclk}]

# J4.C54  som240_2_c54  ALRCLK  -> U25.29 ALRCLK (via R180 33R)
set_property PACKAGE_PIN AG13 [get_ports {codec_alrclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_alrclk}]

# J4.D58  som240_2_d58  ASDATA1 -> U25.27 ASDATA1, codec -> FPGA (via R183 33R)
set_property PACKAGE_PIN AH14 [get_ports {codec_asdata1}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_asdata1}]


################################################################################
# AD1939 codec (U25): DAC serial port
# Only DSDATA1 is routed to the FPGA. DSDATA2-4 go to R177-R179.
################################################################################

# J4.A52  som240_2_a52  DBCLK   -> U25.21 DBCLK  (via R185 33R)
set_property PACKAGE_PIN AB9 [get_ports {codec_dbclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_dbclk}]

# J4.A51  som240_2_a51  DLRCLK  -> U25.22 DLRCLK (via R186 33R)
set_property PACKAGE_PIN AB10 [get_ports {codec_dlrclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_dlrclk}]

# J4.A55  som240_2_a55  DSDATA1 -> U25.20 DSDATA1, FPGA -> codec (via R184 33R)
set_property PACKAGE_PIN Y13 [get_ports {codec_dsdata1}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_dsdata1}]

# If the codec is clock master and you oversample the bit clocks in a fast
# fabric clock (as the old tulip_i2s_to_parallel did), you don't need clock
# constraints on these pins. Mark them asynchronous instead, for example:
# set_false_path -from [get_ports {codec_abclk codec_alrclk codec_asdata1 codec_dbclk codec_dlrclk}]
# If you use a bit clock as a real fabric clock, constrain it to the frequency
# you configure, e.g. 48 kHz x 64 = 3.072 MHz:
# create_clock -period 325.521 -name codec_abclk [get_ports {codec_abclk}]


################################################################################
# AD1939 control: SPI, chip select, reset
# The SPI clock and MOSI are shared with the LCD on J28 (pins 5 and 7). Never
# assert codec_clatch_n and LCD_SPI_CS at the same time.
################################################################################

# J4.D52  som240_2_d52  CODEC_SPI_CLK -> U25.34 CCLK (via R176 33R), J28.5
set_property PACKAGE_PIN AD15 [get_ports {codec_spi_cclk}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_spi_cclk}]

# J4.D53  som240_2_d53  CODEC_MOSI    -> U25.30 CIN  (via R174 33R), J28.7
set_property PACKAGE_PIN AD14 [get_ports {codec_spi_cin}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_spi_cin}]

# J4.A59  som240_2_a59  CODEC_MISO    -> U25.31 COUT (via R175 33R)
set_property PACKAGE_PIN Y12 [get_ports {codec_spi_cout}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_spi_cout}]

# J3.A17  som240_1_a17  HDA11 -> U25.35 /CLATCH (via R203 33R), codec chip select
set_property PACKAGE_PIN H12 [get_ports {codec_clatch_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_clatch_n}]

# J3.D20  som240_1_d20  HDA12 -> U25.14 /PD/RST
# R204 (10k) pulls this low, so the codec stays in reset until the FPGA drives it high.
set_property PACKAGE_PIN E10 [get_ports {codec_rst_n}]
set_property IOSTANDARD LVCMOS33 [get_ports {codec_rst_n}]


################################################################################
# LCD on J28 (SPI clock and MOSI are the codec_spi_* pins above)
################################################################################

# J4.C60  som240_2_c60  HDC11 -> J28.9
set_property PACKAGE_PIN AF13 [get_ports {LCD_SPI_CS}]
set_property IOSTANDARD LVCMOS33 [get_ports {LCD_SPI_CS}]

# J4.C58  som240_2_c58  HDC09 -> J28.11
set_property PACKAGE_PIN AC13 [get_ports {LCD_DS}]
set_property IOSTANDARD LVCMOS33 [get_ports {LCD_DS}]

# J4.A50  som240_2_a50  HDB21 -> J28.13
set_property PACKAGE_PIN AA8 [get_ports {LCD_RST}]
set_property IOSTANDARD LVCMOS33 [get_ports {LCD_RST}]

# J4.C59  som240_2_c59  HDC10 -> J28.15
set_property PACKAGE_PIN AE13 [get_ports {LCD_BL}]
set_property IOSTANDARD LVCMOS33 [get_ports {LCD_BL}]


################################################################################
# Buttons and rotary encoder on J28
# The carrier has no pull-ups on these nets, so internal pull-ups are enabled.
# Remove the PULLUP lines if the panel board has its own.
################################################################################

# J4.A54  som240_2_a54  BUTTONS_0 -> J28.8
set_property PACKAGE_PIN Y14 [get_ports {buttons[0]}]
# J4.A58  som240_2_a58  BUTTONS_1 -> J28.10
set_property PACKAGE_PIN W11 [get_ports {buttons[1]}]
# J4.A56  som240_2_a56  BUTTONS_2 -> J28.12
set_property PACKAGE_PIN W12 [get_ports {buttons[2]}]
# J4.B57  som240_2_b57  BUTTONS_3 -> J28.14
set_property PACKAGE_PIN AB15 [get_ports {buttons[3]}]
# J4.B52  som240_2_b52  BUTTONS_4 -> J28.16
set_property PACKAGE_PIN AA13 [get_ports {buttons[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {buttons[*]}]
set_property PULLUP TRUE [get_ports {buttons[*]}]

# J4.B54  som240_2_b54  HDC14 -> J28.4
set_property PACKAGE_PIN W14 [get_ports {rotary_a}]
# J4.B56  som240_2_b56  HDC15 -> J28.6
set_property PACKAGE_PIN W13 [get_ports {rotary_b}]
set_property IOSTANDARD LVCMOS33 [get_ports {rotary_a rotary_b}]
set_property PULLUP TRUE [get_ports {rotary_a rotary_b}]


################################################################################
# Foot buttons (J21, J24), each with an external RC network
################################################################################

# J3.B18  som240_1_b18  FOOT_BUTTON_0 -> J21 via R200 4.7k / C85 0.1u
set_property PACKAGE_PIN K12 [get_ports {foot_button0}]
set_property IOSTANDARD LVCMOS33 [get_ports {foot_button0}]

# J3.C18  som240_1_c18  FOOT_BUTTON_1 -> J24 via R202 4.7k / C86 0.1u
set_property PACKAGE_PIN H11 [get_ports {foot_button1}]
set_property IOSTANDARD LVCMOS33 [get_ports {foot_button1}]


################################################################################
# Analog pedal ADCs: MCP3221 I2C, 2.2k pull-ups to PL_3V3 on the carrier
# Driven by your mcp3221_i2c modules (mcp3221_i2c_0 = pedal 0, _1 = pedal 1)
################################################################################

# J3.B16  som240_1_b16  ANALOG_PEDAL0_SCL -> U12.5 SCL
set_property PACKAGE_PIN J10 [get_ports {pedal0_scl}]
# J3.B17  som240_1_b17  ANALOG_PEDAL0_SDA -> U12.4 SDA
set_property PACKAGE_PIN K13 [get_ports {pedal0_sda}]
# J3.D17  som240_1_d17  ANALOG_PEDAL1_SCL -> U10.5 SCL
set_property PACKAGE_PIN F10 [get_ports {pedal1_scl}]
# J3.D18  som240_1_d18  ANALOG_PEDAL1_SDA -> U10.4 SDA
set_property PACKAGE_PIN J11 [get_ports {pedal1_sda}]
set_property IOSTANDARD LVCMOS33 [get_ports {pedal0_scl pedal0_sda pedal1_scl pedal1_sda}]


################################################################################
# Fan: active low. HDA20 high -> Q15 on -> Q1 off -> fan off.
# R5 (10k) pulls the pin low, so the fan runs whenever the PL isn't driving it.
################################################################################

# J3.C24  som240_1_c24  HDA20 -> Q15 gate -> Q1 -> J2
set_property PACKAGE_PIN A12 [get_ports {fan_en_b}]
set_property IOSTANDARD LVCMOS33 [get_ports {fan_en_b}]
set_property SLEW SLOW [get_ports {fan_en_b}]
set_property DRIVE 4 [get_ports {fan_en_b}]


################################################################################
# LEDs: 1.8 V HP bank, each driving a DMN3200U low-side switch. High = LED on.
################################################################################

# J3.D13  som240_1_d13  HPA14P -> Q9 gate -> D9 (R71 2k)
set_property PACKAGE_PIN F8 [get_ports {led[0]}]
# J3.D14  som240_1_d14  HPA14N -> Q10 gate -> D10 (R72 2k)
set_property PACKAGE_PIN E8 [get_ports {led[1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {led[*]}]


################################################################################
# USB device VBUS sense: 100k/100k divider from the USB0 VBUS, input only
# (the same node goes to USB2422 U24 VBUS_DET)
################################################################################

# J3.D21  som240_1_d21  HDA13 -> divider R101/R102 -> usb_phy_vbus
set_property PACKAGE_PIN D10 [get_ports {usb_dev_vbus_det}]
set_property IOSTANDARD LVCMOS33 [get_ports {usb_dev_vbus_det}]


################################################################################
# Spare header J5 (pin 1 = PL_3V3, pins 2-3 = GND)
# Not used by kria_bd yet; uncomment when you add a j5_io port.
################################################################################

# J4.B46  som240_2_b46  HDB14 -> J5.4
# set_property PACKAGE_PIN AA11 [get_ports {j5_io[0]}]
# J4.B48  som240_2_b48  HDB15 -> J5.5
# set_property PACKAGE_PIN AA10 [get_ports {j5_io[1]}]
# J4.B50  som240_2_b50  HDB17 -> J5.6
# set_property PACKAGE_PIN AC11 [get_ports {j5_io[2]}]
# J4.A47  som240_2_a47  HDB19 -> J5.7
# set_property PACKAGE_PIN Y10 [get_ports {j5_io[3]}]
# J4.A48  som240_2_a48  HDB20 -> J5.8
# set_property PACKAGE_PIN Y9 [get_ports {j5_io[4]}]
# set_property IOSTANDARD LVCMOS33 [get_ports {j5_io[*]}]
