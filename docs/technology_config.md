# Technology configuration

## Selected platform

- Foundry process/platform: SkyWater SKY130.
- Standard-cell family: SKY130HD.
- OpenROAD platform identifier: `sky130hd`.

## Configuration to reuse from the previous project

Reuse the known-working local PDK and flow setup. Do not reinstall or silently switch libraries. Before the first synthesis/timing run, record:

1. The exact PDK installation/revision (or repository commit/tag, if applicable).
2. The exact Liberty file(s) used for synthesis and STA.
3. The PVT timing corner represented by those Liberty files (for example, process, voltage, and temperature).
4. The RC/parasitic corner used for physical timing, if available.
5. The LEF files used for floorplanning/placement and the corresponding technology LEF.
6. The OpenROAD platform configuration and any flow-specific environment variables.

Do not assume a typical/slow/fast corner from the platform name alone. Use the actual configuration from the previous working flow and keep it fixed for baseline comparisons.

## Project toolchain

- SystemVerilog RTL.
- Verilator and/or the simulator already used successfully in the prior project.
- Yosys for synthesis.
- OpenROAD for physical implementation.
- OpenSTA timing engine (standalone `sta` executable if installed, or the integrated timing commands in the OpenROAD flow).
- KLayout and/or Magic for layout inspection and supported physical checks.
- Python and Tcl for automation/report processing.

## Local version capture

Run `bash scripts/capture_tool_versions.sh` from the repository root. The script records commands available on the host where it is run. Review the output and manually add PDK revision, exact Liberty/LEF filenames, and PVT/RC corner after inspecting the previous project's flow configuration.
