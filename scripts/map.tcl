# Map flip-flops first so ABC can map any inverters added around them.
yosys dfflibmap -liberty $liberty
# Map combinational logic using the target (ps), input driver and output load (fF).
yosys abc -liberty $liberty -constr scripts/constraints/abc.constr -D $target_cpd

# Clean up unused cells and wires.
yosys clean
# Remove the hierarchy markers left by flattening.
yosys delete {t:$scopeinfo}
# Check for undriven wires and other netlist problems.
yosys check -assert
# Check that no internal Yosys cells remain.
yosys select -assert-none {t:$*}
