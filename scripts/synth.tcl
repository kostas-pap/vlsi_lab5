# Load the design, library, target and report path.
source scripts/common.tcl
# Create directories for working files and reports.
file mkdir build reports

# Read the Verilog design.
yosys read_verilog {*}$rtl
# Load the library cell interfaces.
yosys read_liberty -lib $liberty
# Check the module connections and select the top.
yosys hierarchy -check -top $top
# Flatten the hierarchy and lower RTL to logic before technology mapping.
yosys synth -top $top -flatten -noabc
# Map the logic to cells from the selected Liberty.
source scripts/map.tcl

# Save the cell counts and the sum of their Liberty areas.
yosys tee -o $report.area.rpt stat -top $top -liberty $liberty
# Write a gate-level Verilog netlist for both OpenSTA and Icarus.
yosys write_verilog -noattr -noexpr $netlist
# Export the cell instances and connections for inspection as data.
yosys write_json build/netlist.json
