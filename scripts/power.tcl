# Load the mapped design and the cell power tables.
source scripts/load_sta.tcl

# Load the helper that reads the testbench's period from its waveform.
source scripts/vcd_period.tcl
# Use the same full timed VCD for the period and the activity.
set vcd build/simulation.vcd
set clock_period_ps [vcd_period_ps $vcd $scope]
puts "Power uses a ${clock_period_ps} ps period from $vcd."
# Apply the load, input slew and real or virtual clock from the selected SDC.
read_sdc $sdc

# Read pin transitions from the full timed VCD under the DUT scope.
read_vcd -scope $scope $vcd
# Estimate average internal, switching and leakage power in watts.
report_power -digits 6 > $report.power.rpt
