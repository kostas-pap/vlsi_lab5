# Load the design top and selected cell library.
source scripts/common.tcl
# Read the ports of each cell.
yosys read_liberty -lib $liberty
# Read the mapped instances and wires.
yosys read_verilog $netlist
# Select the mapped top module.
yosys hierarchy -check -top $top
# Draw the mapped design with Graphviz.
yosys show -format svg -prefix build/gates $top
