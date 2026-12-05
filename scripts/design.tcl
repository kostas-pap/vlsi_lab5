# List the RTL files for synthesis.
set rtl {rtl/adder.v}
# Name the design module to synthesize and link.
set top adder
# Set the mapping and STA target in picoseconds.
set target_cpd 500
# Set the electrical and timing constraints for this design.
set sdc scripts/constraints/max_delay.sdc
# Match the testbench module and DUT instance in the VCD.
set scope adder_tb/dut
