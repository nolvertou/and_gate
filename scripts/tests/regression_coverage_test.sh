#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/../.."
: "${UVM_HOME:?Set UVM_HOME to an Accellera UVM installation}"
fixture=$(mktemp -d "${TMPDIR:-/tmp}/and_gate-coverage-test.XXXXXX")
cleanup() {
    rm -f "$fixture/tests.list" "$fixture/functional.log" "$fixture/code.log" \
        "$fixture/functional.report" "$fixture/code.report" "$fixture/inputs.report" \
        "$fixture/invalid.log" "$fixture/mixed.log" "$fixture/pass.report" \
        "$fixture/mixed.report" "$fixture/combined.report" \
        "$fixture/mixed/pass_1/status.txt" "$fixture/mixed/pass_1/coverage.dat" \
        "$fixture/mixed/fail_1/status.txt" "$fixture/mixed/fail_1/coverage.dat" \
        "$fixture/mixed/coverage.dat"
    for dir in "$fixture/mixed/pass_1" "$fixture/mixed/fail_1" "$fixture/mixed"; do
        if [ -d "$dir" ]; then rmdir "$dir"; fi
    done
    rmdir "$fixture"
}
trap cleanup EXIT

printf '%s\n' 'and_gate_random_test -seed 123' 'and_gate_directed_test -seed 124' > "$fixture/tests.list"
for mode in functional code; do
    log="$fixture/$mode.log"
    report="$fixture/$mode.report"
    if ! make regression REGRESSION_LIST="$fixture/tests.list" COVERAGE="$mode" > "$log" 2>&1; then
        cat "$log" >&2
        exit 1
    fi
    dir=$(awk '/^Regression results: / { value = $3 } END { print value }' "$log")
    if [ -z "$dir" ] || [ "$(cat "$dir/coverage_mode.txt")" != "$mode" ]; then
        echo "Missing or incorrect coverage mode for $mode" >&2
        exit 1
    fi
    grep -Eq '^and_gate_random_test_1[[:space:]]+PASS[[:space:]]+' "$dir/summary.txt"
    grep -Eq '^and_gate_directed_test_1[[:space:]]+PASS[[:space:]]+' "$dir/summary.txt"
    test -s "$dir/coverage.dat"
    verilator_coverage --report summary,hier "$dir/coverage.dat" > "$report"
    verilator_coverage --report summary,hier "$dir"/and_gate_random_test_1/coverage.dat \
        "$dir"/and_gate_directed_test_1/coverage.dat > "$fixture/inputs.report"
    cmp "$report" "$fixture/inputs.report"
    if [ "$mode" = functional ]; then
        grep -q 'operations.opcode' "$report"
        functional_dir=$dir
    else
        grep -q 'Design Unit Coverage Summary:' "$report"
        grep -q 'and_gate' "$report"
        if grep -q 'operations.opcode' "$report"; then
            echo "Code coverage unexpectedly contains functional coverage" >&2
            exit 1
        fi
    fi
done

mkdir -p "$fixture/mixed/pass_1" "$fixture/mixed/fail_1"
printf 'PASS\n' > "$fixture/mixed/pass_1/status.txt"
printf 'FAIL\n' > "$fixture/mixed/fail_1/status.txt"
cp "$functional_dir/and_gate_random_test_1/coverage.dat" "$fixture/mixed/pass_1/coverage.dat"
cp "$functional_dir/and_gate_directed_test_1/coverage.dat" "$fixture/mixed/fail_1/coverage.dat"
verilator_coverage --report summary,hier "$fixture/mixed/pass_1/coverage.dat" > "$fixture/pass.report"
verilator_coverage --report summary,hier "$fixture/mixed/pass_1/coverage.dat" \
    "$fixture/mixed/fail_1/coverage.dat" > "$fixture/combined.report"
if cmp -s "$fixture/pass.report" "$fixture/combined.report"; then
    echo "Test inputs do not distinguish passing and failed coverage" >&2
    exit 1
fi
bash scripts/merge_regression_coverage.sh "$fixture/mixed" > "$fixture/mixed.log"
grep -q 'Skipping coverage from failed test:' "$fixture/mixed.log"
verilator_coverage --report summary,hier "$fixture/mixed/coverage.dat" > "$fixture/mixed.report"
cmp "$fixture/pass.report" "$fixture/mixed.report"

rm -f "$fixture/mixed/fail_1/coverage.dat"
bash scripts/merge_regression_coverage.sh "$fixture/mixed" > "$fixture/mixed.log"
verilator_coverage --report summary,hier "$fixture/mixed/coverage.dat" > "$fixture/mixed.report"
cmp "$fixture/pass.report" "$fixture/mixed.report"

printf 'FAIL\n' > "$fixture/mixed/pass_1/status.txt"
rm -f "$fixture/mixed/coverage.dat"
if bash scripts/merge_regression_coverage.sh "$fixture/mixed" > "$fixture/mixed.log" 2>&1; then
    echo "Merge unexpectedly succeeded without passing tests" >&2
    exit 1
fi
test ! -e "$fixture/mixed/coverage.dat"

printf 'PASS\n' > "$fixture/mixed/pass_1/status.txt"
rm -f "$fixture/mixed/pass_1/coverage.dat"
if bash scripts/merge_regression_coverage.sh "$fixture/mixed" > "$fixture/mixed.log" 2>&1; then
    echo "Merge unexpectedly succeeded without coverage for a passing test" >&2
    exit 1
fi
test ! -e "$fixture/mixed/coverage.dat"

if make regression COVERAGE=invalid > "$fixture/invalid.log" 2>&1; then
    echo "Invalid coverage mode unexpectedly accepted" >&2
    exit 1
fi
grep -q 'Invalid coverage mode:' "$fixture/invalid.log"
echo "Regression coverage mode tests passed."
