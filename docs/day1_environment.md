# Day 1 - Environment Setup Report

## Operating System
Ubuntu 26.04.1 LTS
WSL2

## Docker
Docker 29.8.1

## ORFS Docker Image
openroad/orfs:latest

Image digest:
sha256:25ecc24f66c161f99a59badb8bd7788bbf3c6f461f0f87dbcf621b9202ba3254

## Host Tools
Git: 2.53.0
Python: 3.14.4
Verilator: 5.032
Yosys: 0.52
OpenSTA: 2.0.17
KLayout: 0.30.0

## ORFS Container Tools
Yosys: 0.68+post
OpenROAD: 26Q4-3723-ge545fa7c8a
KLayout Python module: Verified
OpenROAD report_checks: Verified

## Docker Resources
CPU: 4 cores
Memory: 5.8 GiB
Swap: 4 GiB

## Verification
Docker image downloaded successfully.
OpenROAD execution verified.
Yosys execution verified.
KLayout Python module verified.
OpenROAD timing command verified.
Persistent project directory mount verified.

## Notes
Standalone OpenSTA executable is available on Ubuntu.
OpenROAD provides integrated timing analysis inside ORFS.
Standalone KLayout GUI is available on Ubuntu.
Docker memory allocation should be reviewed before
larger physical-design experiments.
## Hardware Configuration

Host RAM: 8 GB
Docker-visible RAM: 5.8 GiB
Docker CPU allocation: 4 cores
Docker Swap: 4 GiB

## Resource Assessment

System meets the documented minimum RAM
requirement for the small ORFS reference flow.

Large parallel physical-design experiments
will be avoided.
