#!/usr/bin/env bash
# Capture installed tool versions and selected ORFS/SKY130HD metadata.
# This script does not install, build, or modify EDA tools.
set -u

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${REPO_ROOT}/docs/tool_versions.txt"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

ORFS_DIR="${OPENROAD_FLOW_SCRIPTS_DIR:-${HOME}/eda/OpenROAD-flow-scripts}"
if [[ -f "${ORFS_DIR}/env.sh" ]]; then
    # shellcheck disable=SC1090
    source "${ORFS_DIR}/env.sh" >/dev/null 2>&1 || true
fi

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
    if command -v tclsh >/dev/null 2>&1; then
        printf '\n===== TCLSH =====\n' >> "$TMP"
        tclsh <<< 'puts [info patchlevel]' >> "$TMP" 2>&1 || true
    else
        printf '\n===== TCLSH =====\nNOT FOUND in PATH: tclsh\n' >> "$TMP"
    fi

    echo
    echo "===== RELEVANT ENVIRONMENT ====="
    for name in PDK_ROOT PDK STD_CELL_LIBRARY PLATFORM DESIGN_CONFIG OPENROAD FLOW_HOME; do
        if [[ -n "${!name-}" ]]; then
            printf '%s=%s\n' "$name" "${!name}"
        else
            printf '%s=<not set>\n' "$name"
        fi
    done

    echo
    echo "===== OPENROAD FLOW SCRIPTS ====="
    if [[ -d "${ORFS_DIR}" ]]; then
        echo "ORFS_DIR=${ORFS_DIR}"
        if git -C "${ORFS_DIR}" rev-parse --short HEAD >/dev/null 2>&1; then
            echo "ORFS_GIT_COMMIT=$(git -C "${ORFS_DIR}" rev-parse HEAD)"
        else
            echo "ORFS_GIT_COMMIT=<not a Git checkout or unavailable>"
        fi
    else
        echo "ORFS_DIR=<not found at ${ORFS_DIR}>"
    fi

    echo
    echo "===== SKY130HD PLATFORM FILES ====="
    PLATFORM_DIR="${ORFS_DIR}/flow/platforms/sky130hd"
    if [[ -f "${PLATFORM_DIR}/config.mk" ]]; then
        echo "PLATFORM_DIR=${PLATFORM_DIR}"
        grep -E '^(export (PROCESS|TECH_LEF|SC_LEF|LIB_FILES|PLACE_SITE|MIN_ROUTING_LAYER|MIN_CLK_ROUTING_LAYER|MAX_ROUTING_LAYER|RCX_RULES))' \
            "${PLATFORM_DIR}/config.mk" || true
        for file in \
            "${PLATFORM_DIR}/lef/sky130_fd_sc_hd.tlef" \
            "${PLATFORM_DIR}/lef/sky130_fd_sc_hd_merged.lef" \
            "${PLATFORM_DIR}/lib/sky130_fd_sc_hd__tt_025C_1v80.lib" \
            "${PLATFORM_DIR}/setRC.tcl" \
            "${PLATFORM_DIR}/rcx_patterns.rules"; do
            if [[ -e "$file" ]]; then
                ls -l "$file"
            else
                echo "MISSING: $file"
            fi
        done
    else
        echo "SKY130HD config.mk not found under ${PLATFORM_DIR}"
    fi
} > "$TMP"

cp "$TMP" "$OUT"
echo "Wrote local tool-version record to: $OUT"
echo "Review the record; the script does not build or install missing tools."
