# VLSI Lab 5

## 1. Required background

This assignment follows `Lab5_VLSI_2026.pdf`, the main document for the lab. Read Section 1 of the PDF for the required background before starting the exercises.

## 2. Preparation

Download and extract the supplied ZIP. Enter the resulting `vlsi_lab5` directory and run all exercise commands from there. Follow [INSTALL.md](INSTALL.md) to install the tools before starting.

As you run the commands, study the corresponding circuits and scripts. If a point or question is unclear, make a reasonable assumption, state it in your report, and briefly justify it.

## 3. Exercise: Analyze a combinational circuit

Inspect the structural Verilog in `rtl/adder.v`. The commented `generate` block shows an equivalent way to build the circuit, which is useful for larger circuits.

**Question.** What circuit does the file implement? How wide are its inputs?

### 3.1. Logic simulation

The testbench in `tb/adder_tb.v` supplies inputs to the DUT and checks its output for every possible addition.

```bash
mkdir -p build reports
iverilog -g2012 -s adder_tb -o build/rtl.vvp rtl/adder.v tb/adder_tb.v
vvp build/rtl.vvp +period_ps=500 +vcd=build/adder_rtl.vcd
gtkwave build/adder_rtl.vcd
```

Check that `vvp` prints `PASS adder_tb checks=65536`.

**Question.** Look at `tb/adder_tb.v`. Is this the result you expected?

In GTKWave, add `a`, `b`, and `sum` from `adder_tb` and display them in unsigned decimal. Observe the inputs and output over time. This simulation uses ideal gates, so transitions are instantaneous.

### 3.2. Circuit synthesis

Use the ASAP7 7 nm technology. Select the basic Liberty file in `scripts/common.tcl`.

```tcl
set liberty tech_lib/lib/ASAP7nm_basic.lib
```

Find `time_unit`, `capacitive_load_unit`, `cell`, `function`, and `cell_rise` in the Liberty file.

**Question.** Compare the delay tables for cells that implement the same logic function with different drive strengths.

The settings in `scripts/design.tcl` specify the RTL, top module, target delay in ps, SDC constraints, and DUT scope used to match VCD switching activity during power analysis.

```tcl
set rtl {rtl/adder.v}
set top adder
set target_cpd 500
set sdc scripts/constraints/max_delay.sdc
set scope adder_tb/dut
```

Run synthesis. Find the `-D $target_cpd` option in `scripts/map.tcl`, where ABC maps the design to the library's standard cells.

```bash
yosys -c scripts/synth.tcl
cat reports/adder_ASAP7nm_basic_cpd500ps.area.rpt
```

**Question.** What is the circuit's area, and how many gates does it have?

Inspect the synthesized netlist and generate the schematic with Graphviz.

```bash
cat build/netlist.v
yosys -c scripts/show.tcl
```

Open `build/gates.svg` in a browser or another viewer. Pick a gate in the netlist and find its corresponding `cell (...)` in `ASAP7nm_basic.lib`.

**Question.** What are the cell's `area` and `function`?

### 3.3. Timing analysis

Run OpenSTA on the mapped netlist using the Liberty library and SDC constraints. The script reports the worst path and writes gate delays to `build/native.sdf`.

```bash
sta -exit scripts/sta.tcl
cat reports/adder_ASAP7nm_basic_cpd500ps.sta.rpt
```

Read the critical-path delay (CPD) from the positive `data arrival time`. The signed `slack` shows by how much the path meets or violates the target.

**Question.** Where does the critical path start and end? Explain whether you expected these endpoints. What is the circuit delay?

### 3.4. Timing simulation

Simulate the mapped netlist with SDF gate delays. Convert the native SDF to the subset Icarus supports. The timing simulation compiles the netlist, cell models, and testbench with `-gspecify` and `-Ttyp`. The testbench applies the delays using `$sdf_annotate`.

```bash
python3 scripts/prepare_icarus_sdf.py build/native.sdf build/design.sdf
iverilog -g2012 -gspecify -Ttyp -DTIMED -s adder_tb -o build/timed.vvp \
    tech_lib/cells.v build/netlist.v tb/adder_tb.v
vvp build/timed.vvp +sdf=build/design.sdf +period_ps=500 \
    +vcd=build/simulation.vcd -sdf-warn
gtkwave build/simulation.vcd
```

Check for `PASS adder_tb checks=65536`.

**Question.** Try several values of `period_ps`, including larger and especially much smaller values. Do you always get correct results? Explain.

### 3.5. Power analysis

Use the 500 ps timing simulation VCD to assign switching activity to the mapped gates. Save the ordered-input power report for comparison.

```bash
vvp build/timed.vvp +sdf=build/design.sdf +period_ps=500 \
    +vcd=build/simulation.vcd -sdf-warn
sta -exit scripts/power.tcl
cat reports/adder_ASAP7nm_basic_cpd500ps.power.rpt
cp reports/adder_ASAP7nm_basic_cpd500ps.power.rpt \
    reports/adder_ASAP7nm_basic_cpd500ps.power.1.rpt
```

**Question.** What is the circuit's total power? How much is static power and how much is switching power?

Complete `tb/adder_random_tb.v` to apply 5,000 random inputs. You can use `{a, b} = $random(seed)`.

```bash
iverilog -g2012 -gspecify -Ttyp -DTIMED -s adder_tb -o build/random.vvp \
    tech_lib/cells.v build/netlist.v tb/adder_random_tb.v
vvp build/random.vvp +sdf=build/design.sdf +period_ps=500 \
    +vcd=build/simulation.vcd -sdf-warn
```

Check that the circuit works correctly, for example by looking for `PASS adder_tb checks=5000`.

**Question.** Measure power again. What do you observe? Compare with `adder_ASAP7nm_basic_cpd500ps.power.1.rpt` and explain the difference.

## 4. Exercise: Area and performance

Sweep `target_cpd` from 270 through 350 ps in 10 ps steps. For each target, synthesize to measure area and run STA to measure achieved CPD. Change `target_cpd` in `scripts/design.tcl`. For example

```tcl
set target_cpd 270
```

Run the following commands. Use the corresponding report filenames at each target.

```bash
yosys -c scripts/synth.tcl
sta -exit scripts/sta.tcl
cat reports/adder_ASAP7nm_basic_cpd270ps.area.rpt reports/adder_ASAP7nm_basic_cpd270ps.sta.rpt
```

**Question.** Record the target in ps, achieved CPD in ps, and area in µm² for every target. What do you observe?

## 5. Exercise: Change the library

Select `ASAP7nm_full.lib` using `liberty` in `scripts/common.tcl`. Set `target_cpd` to 300 ps and run synthesis and STA.

**Question.** What do you observe in the new netlist? Compare area and CPD with the 300 ps results from Section 4. What could explain the difference?

To target the fastest adder, set `target_cpd` to 1 ps and synthesize again. Measure area, CPD, and power. Choose a suitable `period_ps` for timing simulation and use random inputs for the power estimate.

**Question.** What period did you choose, and why? What area, CPD, and power did you measure?

## 6. Exercise: Add registers

Complete `rtl/adder_reg.v` by adding registers at the inputs and output of the circuit. Continue using `ASAP7nm_full.lib`.

First check the design and inspect its waveform.

```bash
iverilog -g2012 -s adder_reg_tb -o build/adder_reg_rtl.vvp \
    rtl/adder.v rtl/adder_reg.v tb/adder_reg_tb.v
vvp build/adder_reg_rtl.vvp +period_ps=500 +vcd=build/adder_reg_rtl.vcd
gtkwave build/adder_reg_rtl.vcd
```

Check for `PASS adder_reg_tb checks=65536`.

Before synthesis, change the configuration as follows. For this synchronous circuit, `target_cpd` is the desired clock period. The 1 ps target will be missed, but STA can tell you what period the circuit can operate at.

```tcl
set rtl {rtl/adder.v rtl/adder_reg.v}
set top adder_reg
set target_cpd 1
set sdc scripts/constraints/clocked.sdc
set scope adder_reg_tb/dut
```

**Question.** Synthesize the circuit and measure area and CPD.

```bash
yosys -c scripts/synth.tcl
sta -exit scripts/sta.tcl
cat reports/adder_reg_ASAP7nm_full_cpd1ps.area.rpt reports/adder_reg_ASAP7nm_full_cpd1ps.sta.rpt
```

**Question.** How much area do the registers occupy? Study the critical path. Where does it now start and end?

**Question.** How much delay do the registers add, and what causes the overhead?

Choose a suitable `period_ps` for timing simulation and modify `tb/adder_reg_tb.v` to apply 5,000 random inputs. Measure power.

**Question.** What is the total power? How much is attributable to the registers?

**Question.** Compare your measurements with the preceding exercise.

## 7. Exercise: Study different circuit architectures

Implement an 8-bit [carry-lookahead adder](https://en.wikipedia.org/wiki/Carry-lookahead_adder) (CLA) in structural Verilog in `rtl/adder_cla.v`. Use two groups of four bits. Verify all possible inputs and estimate power with 5,000 random inputs. Reuse the RCA testbenches by changing the DUT instance. Use `ASAP7nm_full.lib` and a 1 ps synthesis target. Update `scripts/design.tcl` for a combinational circuit without a clock.

**Question.** Measure area, CPD, and power.

Repeat the procedure using the addition operator (`+`) to describe the adder. Continue using `ASAP7nm_full.lib`.

**Question.** Measure area, CPD, and power.

**Question.** Put the measurements for the RCA from Section 5, the CLA, and the adder described using `+` in one table.

**Question.** Compare and discuss the results.

## 8. Deliverables

Upload a ZIP to Helios containing the PDF report and all Verilog files you developed, including circuit descriptions and testbenches.
