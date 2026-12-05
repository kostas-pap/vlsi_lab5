# Select the Liberty file for mapping, timing and power.
set liberty tech_lib/lib/ASAP7nm_basic.lib
# Share the mapped Verilog path across synthesis, schematic, timing and power.
set netlist build/netlist.v

# Load the RTL, top, target, SDC and VCD scope for this design.
source scripts/design.tcl

# Label the reports with the requested delay.
set requirement cpd${target_cpd}ps
# Get the library name from its filename.
set library_name [file rootname [file tail $liberty]]
# Give every report from this experiment the same filename stem.
set report reports/${top}_${library_name}_${requirement}
