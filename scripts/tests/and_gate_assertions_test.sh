#!/usr/bin/env bash
set -u -o pipefail

cd "$(dirname "$0")/../.." || exit 1
ulimit -c 0
mkdir -p build
log=$(mktemp "${TMPDIR:-/tmp}/and_gate-assertions-test.XXXXXX") || exit 1
trap 'rm -f "$log"' EXIT

if ! "${VERILATOR:-verilator}" --binary --timing --assert --timescale 1ns/1ps \
    -j 2 -Wno-fatal --top-module and_gate_assertions_test --Mdir build/assertions_test \
    rtl/and_gate.sv tb/assertions/and_gate_assertions.sv \
    tb/assertions/tests/and_gate_assertions_test.sv > "$log" 2>&1; then
    cat "$log" >&2
    exit 1
fi

simulator=./build/assertions_test/Vand_gate_assertions_test
for test_case in good invalid; do
    if ! "$simulator" "+CASE=$test_case" > "$log" 2>&1; then
        cat "$log" >&2
        exit 1
    fi
done

# One corrupted output can trip dependent assertions too, so keep running
# past the first error and require the message for the targeted output.
for output in y; do
    "$simulator" "+CASE=fault_$output" +verilator+error+limit+1000000 > "$log" 2>&1
    if ! grep -Fq "and_gate $output mismatch" "$log"; then
        echo "Missing expected assertion message for $output" >&2
        cat "$log" >&2
        exit 1
    fi
done
echo "and_gate assertion tests passed."
