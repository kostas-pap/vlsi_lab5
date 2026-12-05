# Give OpenSTA a virtual clock for reading combinational VCD activity.
create_clock -name vectors -period $clock_period_ps
# Apply a 20 ps transition to every input.
set_input_transition 20 [all_inputs]
# Model one reference flip-flop input on each output in fF.
set_load 0.56 [all_outputs]
# Set the maximum delay from the primary inputs to the primary outputs.
set_max_delay $target_cpd -from [all_inputs] -to [all_outputs]
