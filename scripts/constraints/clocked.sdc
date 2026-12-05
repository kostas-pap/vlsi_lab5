# Define the clock on the design's clk input.
create_clock -name core -period $clock_period_ps [get_ports clk]
# Apply a 20 ps transition to the ideal clock.
set_clock_transition 20 [get_clocks core]

# Select the input ports that carry data and controls.
set data_inputs [all_inputs -no_clocks]
# Set the data transition to 20 ps.
set_input_transition 20 $data_inputs
# Model one reference flip-flop input on each output in fF.
set_load 0.56 [all_outputs]
# Allow up to 100 ps for the upstream source to provide data.
set_input_delay -clock core -max 100 $data_inputs
# Allow the upstream source to change as early as the clock edge.
set_input_delay -clock core -min 0 $data_inputs
# Reserve 100 ps for the receiving circuit's setup budget.
set_output_delay -clock core -max 100 [all_outputs]
# Use a zero external minimum output delay.
set_output_delay -clock core -min 0 [all_outputs]
