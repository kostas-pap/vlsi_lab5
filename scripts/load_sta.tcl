# Load the same design and library selections used for synthesis.
source scripts/common.tcl
# Read cell timing and power data.
read_liberty $liberty
# Read the gate-level connections.
read_verilog $netlist
# Resolve the cells under the selected top module.
link_design $top
# Interpret the SDC time and load values in ps and fF.
set_cmd_units -time ps -capacitance fF
