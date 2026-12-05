# Load the mapped design and Liberty.
source scripts/load_sta.tcl
# Check the clocked design at the requested timing target.
set clock_period_ps $target_cpd
# Apply the selected timing and electrical constraints.
read_sdc $sdc
# Display the time and capacitance units.
report_units

# OpenSTA reports one worst path in the lab’s single path group.
report_checks -path_delay max -digits 3 > $report.sta.rpt
# Export the calculated delays for timing simulation.
write_sdf -include_typ -digits 3 build/native.sdf
