# Day 1 Completion Record — Scope and Toolchain

## Completed

- Defined the project as a standalone 8 × 8 signed INT8 matrix-multiply accelerator IP.
- Recorded the mathematical operation `C[i][j] = sum(k=0..7) A[i][k] × B[k][j]`.
- Recorded row-major matrix loading and 19-bit signed full-precision output as the initial functional assumptions.
- Set an initial 10 ns (100 MHz) clock target for experimentation; this is not a timing-closure claim.
- Documented the proposed load / compute / result-stream interface for Day 2 refinement.
- Selected SKY130HD and identified the exact primary Liberty, technology LEF, standard-cell LEF, routing layers, and RC setup files in the local ORFS platform configuration.
- Captured actual local versions for Yosys, OpenSTA, Verilator, Python, and Git.
- Created the project repository structure and documentation.

## Deferred by choice (not Day 1 blockers)

- Build or install the OpenROAD executable and run the ORFS GCD smoke test.
- Investigate the RCX rules symlink in more depth and establish a named RC extraction corner, if the flow exposes one.
- Install or expose optional executables not currently found in PATH: Icarus Verilog, KLayout, Magic, and Tclsh.
- Capture the PDK revision/tag and ORFS Git commit.

These items must be resolved before relying on a full RTL-to-GDSII physical run, but are deferred so that architecture learning can proceed. The current Day 1 record must not be interpreted as proof that OpenROAD physical implementation or extraction is working.

## Final local Git checkpoint

Run these commands from the project root on the EDA machine:

```bash
git init -b main
git add .
git status --short
git commit -m "Day 1: define INT8 matrix multiplier scope and SKY130HD setup"
```

If Git asks for an identity and one has not been configured, set a repository-local identity first:

```bash
git config user.name "Your Name"
git config user.email "your-email@example.com"
```

Use the user's real preferred commit identity; the example values above are placeholders.

## Day 1 exit decision

**Day 1 scope, repository, and technology documentation: complete.**

**Physical-flow executable verification: explicitly deferred.**

Proceed to Day 2 architecture work while keeping the deferred toolchain items visible in the project notes. Revisit them before the first synthesis/physical implementation milestone.
