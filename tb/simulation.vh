// Each testbench calls this task at time zero.
task setup_simulation;
    string vcd_path;
`ifdef TIMED
    string sdf_path;
    integer sdf_file;
`endif
    begin
        // Allow vvp to set the vector or clock period.
        if ($value$plusargs("period_ps=%d", period_ps) && period_ps <= 0)
            $fatal(1, "Use a positive +period_ps value.");

`ifdef TIMED
        // Load the Icarus-compatible cell delays into the mapped DUT.
        if (!$value$plusargs("sdf=%s", sdf_path))
            $fatal(1, "Supply +sdf=build/design.sdf for timed simulation.");
        sdf_file = $fopen(sdf_path, "r");
        if (!sdf_file) $fatal(1, "Cannot open SDF %s", sdf_path);
        $fclose(sdf_file);
        $sdf_annotate(sdf_path, dut);
`endif

        // Both GTKWave and OpenSTA use this waveform.
        if (!$value$plusargs("vcd=%s", vcd_path))
            vcd_path = "build/simulation.vcd";
        $dumpfile(vcd_path);
    end
endtask
