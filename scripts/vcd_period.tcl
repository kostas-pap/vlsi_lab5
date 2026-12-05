# Read the integer period_ps from the testbench that contains the DUT.
proc vcd_period_ps {vcd dut_scope} {
    set bench [lrange [split $dut_scope /] 0 end-1]
    set scopes {}
    set period_id {}
    set stream [open $vcd r]
    try {
        # Find the VCD identifier in the header. Identifiers can be punctuation.
        while {[gets $stream line] >= 0} {
            set fields [regexp -all -inline {\S+} $line]
            switch -- [lindex $fields 0] {
                {$scope} { lappend scopes [lindex $fields 2] }
                {$upscope} { set scopes [lrange $scopes 0 end-1] }
                {$var} {
                    if {$scopes eq $bench && [lindex $fields 4] eq "period_ps"} {
                        set period_id [lindex $fields 3]
                    }
                }
                {$enddefinitions} { break }
            }
        }
        if {$period_id eq {}} {
            error "Missing period_ps in [join $bench /] in $vcd. Use the full timed testbench VCD."
        }
        # Read the initial value and stop before the first positive timestamp.
        while {[gets $stream line] >= 0} {
            if {[regexp {^#([0-9]+)\s*$} $line -> tick] && $tick > 0} { break }
            if {[regexp {^b(\S+)\s+(\S+)\s*$} $line -> bits id] && $id eq $period_id} {
                if {[regexp {^[01]+$} $bits]} {
                    set period [scan $bits %b]
                    if {$period > 0 && $period <= 2147483647} { return $period }
                }
                error "period_ps must be a known, positive Verilog integer in $vcd."
            }
        }
        error "Missing initial value for period_ps in $vcd. Use the full timed testbench VCD."
    } finally {
        close $stream
    }
}
