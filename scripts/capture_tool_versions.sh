#!/usr/bin/env bash
# Capture versions from the local EDA environment without installing or changing tools.
set -u

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${REPO_ROOT}/docs/tool_versions.txt"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

record() {
    local label="$1"
    shift
    printf '\n===== %s =====\n' "$label" >> "$TMP"
    if command -v "$1" >/dev/null 2>&1; then
        "$@" >> "$TMP" 2>&1 || true
    else
        printf 'NOT FOUND in PATH: %s\n' "$1" >> "$TMP"
    fi
}

{
    echo "DAY 1 TOOL-VERSION RECORD"
    echo "========================"
    echo "Captured at: $(date -Is 2>/dev/null || date)"
    echo "Host: $(hostname 2>/dev/null || echo unknown)"
    echo "Working directory: ${REPO_ROOT}"
    echo
    echo "===== SYSTEM ====="
    uname -a 2>&1 || true
    if command -v lsb_release >/dev/null 2>&1; then lsb_release -a 2>&1 || true; fi
    echo "CPU logical cores: $(nproc 2>/dev/null || echo unknown)"
    if command -v free >/dev/null 2>&1; then free -h 2>&1 || true; fi
    if command -v df >/dev/null 2>&1; then df -h "${REPO_ROOT}" 2>&1 || true; fi

    record "GIT" git --version
    record "PYTHON" python3 --version
    record "VERILATOR" verilator --version
    record "IVERILOG" iverilog -V
    record "YOSYS" yosys -V
    record "OPENROAD" openroad -version
    record "STANDALONE OPENSTA" sta -version
    record "KLAYOUT" klayout -v
    record "MAGIC" magic --version
    record "TCLSH" tclsh <<< 'puts [info patchlevel]'

    echo
    echo "===== RELEVANT ENVIRONMENT ====="
    for name in PDK_ROOT PDK STD_CELL_LIBRARY PLATFORM DESIGN_CONFIG OPENROAD_FLOW_DIR; do
        if [[ -n "${!name-}" ]]; then
            printf '%s=%s\n' "$name" "${!name}"
        else
            printf '%s=<not set>\n' "$name"
        fi
    done

    echo
    echo "===== SKY130HD CONFIGURATION REMINDER ====="
    echo "Platform selected for this project: sky130hd"
    echo "Exact PDK revision, Liberty/LEF file names, PVT corner, and RC corner must be copied from the known-working local flow configuration."
} > "$TMP"

cp "$TMP" "$OUT"
echo "Wrote local tool-version record to: $OUT"
echo "Review it and append the exact PDK/Liberty/LEF and timing-corner details."
