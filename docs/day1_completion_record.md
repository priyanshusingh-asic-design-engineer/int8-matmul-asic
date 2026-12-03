# Day 1 Completion Record — Scope and Toolchain

## Completed

- Defined the project as a standalone 8 × 8 signed INT8 matrix-multiply accelerator IP.
- Recorded the mathematical operation `C[i][j] = sum(k=0..7) A[i][k] × B[k][j]`.
- Recorded row-major matrix loading and 19-bit signed full-precision output as the initial functional assumptions.
- Set an initial 10 ns (100 MHz) clock target for experimentation; this is not a timing-closure claim.
- Documented the initial load / compute / result interface proposal; it was refined and superseded by the Day 2 address-based result-read contract.
- Selected SKY130HD and identified the exact primary Liberty, technology LEF, standard-cell LEF, routing layers, and RC setup files in the local ORFS platform configuration.
- Captured actual local versions for Yosys, OpenSTA, Verilator, Python, and Git.
- Created the project repository structure and documentation.

## Deferred by choice (not Day 1 blockers)

- Build or install the OpenROAD executable and run the ORFS GCD smoke test.
- Investigate the RCX rules symlink in more depth and establish a named RC extraction corner, if the flow exposes one.
- Install or expose optional executables not currently found in PATH: Icarus Verilog, KLayout, Magic, and Tclsh.
- Capture the PDK revision/tag and ORFS Git commit.

These items must be resolved before relying on a full RTL-to-GDSII physical run, but are deferred so that architecture learning can proceed. The current Day 1 record must not be interpreted as proof that OpenROAD physical implementation or extraction is working.

## Git checkpoint

The user successfully pushed the initial project to the GitHub `main` branch. The terminal confirmed that `main` tracks `origin/main`. The Day 2 architecture files should be committed as a subsequent checkpoint.

## Day 1 exit decision

**Day 1 scope, repository, and technology documentation: complete.**

**Physical-flow executable verification: explicitly deferred.**

Proceed to Day 2 architecture work while keeping the deferred toolchain items visible in the project notes. Revisit them before the first synthesis/physical implementation milestone.
