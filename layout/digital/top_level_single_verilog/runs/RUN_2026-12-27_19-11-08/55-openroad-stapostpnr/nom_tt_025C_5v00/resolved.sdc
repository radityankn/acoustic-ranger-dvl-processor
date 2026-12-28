###############################################################################
# Created by write_sdc
# Sun Dec 27 19:13:32 2026
###############################################################################
current_design top_level
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name system_clock -period 100.0000 [get_ports {CLK_IN}]
set_clock_uncertainty 0.5000 system_clock
set_propagated_clock [get_clocks {system_clock}]
create_clock -name signal_clock -period 4000.0000 [get_ports {RX_IN_P}]
set_propagated_clock [get_clocks {signal_clock}]
set_clock_groups -name asynchronous_clock -asynchronous \
 -group [get_clocks {signal_clock}]\
 -group [get_clocks {system_clock}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {BPF_OUT}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO0_IN}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO1_IN}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {IN_BPF}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {IN_SCHMITT}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {JUNCTION}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {NRST_IN}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {OTA_IN_M}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {RX_IN_N}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {RX_IN_P}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SCL}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SDA_IN}]
set_input_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {TRIG_OUT_IN}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {BPF_OUT}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {CLK_IN_PD}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {CLK_IN_PU}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO0_CS}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO0_IE}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO0_OE}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO0_OUT}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO0_PD}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO0_PDRV0}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO0_PDRV1}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO0_PU}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO0_SL}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO1_CS}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO1_IE}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO1_OE}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO1_OUT}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO1_PD}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO1_PDRV0}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO1_PDRV1}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO1_PU}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {GPIO1_SL}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {IN_BPF}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {IN_SCHMITT}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {JUNCTION}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {NRST_IN_PD}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {NRST_IN_PU}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {OTA_IN_M}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SCL_PD}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SCL_PU}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SDA_CS}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SDA_IE}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SDA_OE}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SDA_OUT}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SDA_PD}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SDA_PDRV0}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SDA_PDRV1}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SDA_PU}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {SDA_SL}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {TRIG_OUT_CS}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {TRIG_OUT_IE}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {TRIG_OUT_OE}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {TRIG_OUT_OUT}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {TRIG_OUT_PD}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {TRIG_OUT_PDRV0}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {TRIG_OUT_PDRV1}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {TRIG_OUT_PU}]
set_output_delay 20.0000 -clock [get_clocks {system_clock}] -add_delay [get_ports {TRIG_OUT_SL}]
###############################################################################
# Environment
###############################################################################
###############################################################################
# Design Rules
###############################################################################
