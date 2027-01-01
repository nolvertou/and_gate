#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/../.."
fixture=$(mktemp -d "${TMPDIR:-/tmp}/and_gate-report-test.XXXXXX")
cleanup() {
    rm -f "$fixture/pass_1/status.txt" "$fixture/pass_1/simulation.log" \
        "$fixture/fail_1/status.txt" "$fixture/fail_1/simulation.log" \
        "$fixture/fail_2/status.txt" "$fixture/fail_2/simulation.log" \
        "$fixture/simulator_1/status.txt" "$fixture/simulator_1/simulation.log" \
        "$fixture/incomplete_1/simulation.log" "$fixture/summary.txt"
    rmdir "$fixture/pass_1" "$fixture/fail_1" "$fixture/fail_2" \
        "$fixture/simulator_1" "$fixture/incomplete_1" "$fixture"
}
trap cleanup EXIT

mkdir "$fixture/pass_1" "$fixture/fail_1" "$fixture/fail_2" \
    "$fixture/simulator_1" "$fixture/incomplete_1"
printf 'PASS\n' > "$fixture/pass_1/status.txt"
printf 'TB_CLOCK_CYCLES: 65\n' > "$fixture/pass_1/simulation.log"
printf 'FAIL\n' > "$fixture/fail_1/status.txt"
printf 'UVM_ERROR @ 10: reporter [MISMATCH] wrong result\nUVM_ERROR @ 20: reporter [MISMATCH] wrong result\nTB_CLOCK_CYCLES: 2\n' \
    > "$fixture/fail_1/simulation.log"
printf 'FAIL\n' > "$fixture/fail_2/status.txt"
printf 'UVM_ERROR @ 10: reporter [MISMATCH] wrong result\nUVM_FATAL @ 20: reporter [TIMEOUT] timeout\n' \
    > "$fixture/fail_2/simulation.log"
printf 'FAIL\n' > "$fixture/simulator_1/status.txt"
printf 'Simulator aborted\n' > "$fixture/simulator_1/simulation.log"
printf 'Simulation interrupted\n' > "$fixture/incomplete_1/simulation.log"

bash scripts/report_regression.sh "$fixture"
awk '
    $1 == "pass_1" && $2 == "PASS" && $3 == 65 { pass++ }
    $1 == "fail_1" && $2 == "FAIL" && $3 == 2 { fail1++ }
    $1 == "fail_2" && $2 == "FAIL" && $3 == "-" { fail2++ }
    $1 == "simulator_1" && $2 == "FAIL" && $3 == "-" { simulator++ }
    $1 == "incomplete_1" && $2 == "INCOMPLETE" && $3 == "-" { incomplete++ }
    /^UVM_ERROR\/MISMATCH:$/ { bucket = "mismatch"; next }
    /^UVM_FATAL\/TIMEOUT:$/ { bucket = "timeout"; next }
    /^SIMULATOR_OR_RUN_FAILURE:$/ { bucket = "simulator"; next }
    /^INCOMPLETE:$/ { bucket = "incomplete"; next }
    /^$/ { bucket = ""; next }
    bucket == "mismatch" && $1 == "fail_1" { mismatch1++ }
    bucket == "mismatch" && $1 == "fail_2" { mismatch2++ }
    bucket == "timeout" && $1 == "fail_2" { timeout++ }
    bucket == "simulator" && $1 == "simulator_1" { simulator_bucket++ }
    bucket == "incomplete" && $1 == "incomplete_1" { incomplete_bucket++ }
    END {
        if (pass != 1 || fail1 != 1 || fail2 != 1 || simulator != 1 ||
            incomplete != 1 || mismatch1 != 1 || mismatch2 != 1 || timeout != 1 ||
            simulator_bucket != 1 || incomplete_bucket != 1) exit 1
    }
' "$fixture/summary.txt"
echo "Regression report tests passed."
