# Experiment Naming Convention

## 1. Experiment identification

Every PPA optimization experiment receives a unique ID.

Format: EXPXXX

Examples:
- EXP001: A-memory row prefetching
- EXP002: Alternative memory organization
- EXP003: MAC datapath optimization

Experiment IDs must never be reused.

## 2. Directory naming

Format:

EXPXXX_short_description

Example:

EXP001_a_row_prefetch

## 3. Directory organization

scripts/experiments/EXP001_a_row_prefetch/
reports/experiments/EXP001_a_row_prefetch/
results/experiments/EXP001_a_row_prefetch/

## 4. File naming

Synthesis:
synth.log
mapped_netlist.v

Timing:
sta_setup.rpt
sta_hold.rpt
sta_wns.rpt
sta_tns.rpt

PPA:
qor_summary.csv

Documentation:
experiment_notes.md

## 5. Experiment requirements

Every experiment must record:

- Experiment ID
- Objective
- Baseline commit
- RTL modifications
- Synthesis configuration
- Timing constraints
- Tool versions
- Cell area
- Sequential and combinational cell counts
- Setup WNS and TNS
- Hold timing
- Critical path
- Functional verification result

## 6. Comparison rules

- Use the same technology library and timing corner.
- Keep clock and I/O constraints consistent.
- Run the same functional regression.
- Change one major architectural variable at a time.
- Compare every experiment against the frozen baseline.
- Never overwrite previous experiment results.
