#!/usr/bin/env bash
set -u -o pipefail

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
    echo "Usage: bash scripts/run_regression.sh <test-list> [functional|code]" >&2
    exit 1
fi

list=$1
coverage_mode=${2-functional}
case "$coverage_mode" in
    functional|code) ;;
    *)
        echo "Invalid coverage mode: $coverage_mode (use functional or code)." >&2
        exit 1
        ;;
esac
if [ ! -r "$list" ] || [ ! -f "$list" ]; then
    echo "Cannot read regression list: $list" >&2
    exit 1
fi

total=0
failed=0
line_number=0
regression_dir=
report_on_exit() {
    result=$?
    trap - EXIT
    if [ -n "$regression_dir" ]; then
        if ! bash scripts/report_regression.sh "$regression_dir"; then
            echo "Could not generate regression report: $regression_dir" >&2
            result=1
        fi
    fi
    exit "$result"
}
trap report_on_exit EXIT

while IFS= read -r line || [ -n "$line" ]; do
    line_number=$((line_number + 1))
    line=${line%$'\r'}
    line=${line%%#*}
    line=${line#"${line%%[![:space:]]*}"}
    line=${line%"${line##*[![:space:]]}"}
    [ -n "$line" ] || continue
    read -r test_name option seed extra <<< "$line"
    case "$test_name" in
        *[!a-zA-Z0-9_]*|[0-9]*)
            echo "Invalid test name in $list:$line_number: $test_name" >&2
            exit 1
            ;;
    esac
    args=("+UVM_TESTNAME=$test_name")
    if [ -n "$option" ]; then
        if [ "$option" != "-seed" ] || [ -z "$seed" ] || [ -n "$extra" ] ||
           [[ ! "$seed" =~ ^[0-9]{1,10}$ ]]; then
            echo "Expected '<test_name> [-seed <0..2147483647>]' in $list:$line_number" >&2
            exit 1
        fi
        seed=$((10#$seed))
        if [ "$seed" -gt 2147483647 ]; then
            echo "Seed out of range in $list:$line_number: $seed" >&2
            exit 1
        fi
        args+=("+verilator+seed+$seed")
    fi
    if [ -z "$regression_dir" ]; then
        regression_root=test_run
        mkdir -p "$regression_root" || exit 1
        version=1
        while :; do
            regression_dir="${regression_root}/regression_${version}"
            if mkdir "$regression_dir" 2>/dev/null; then
                break
            fi
            if [ -e "$regression_dir" ] || [ -L "$regression_dir" ]; then
                version=$((version + 1))
            else
                echo "Cannot create regression directory: $regression_dir" >&2
                exit 1
            fi
        done
        if ! printf '%s\n' "$coverage_mode" > "$regression_dir/coverage_mode.txt"; then
            echo "Cannot record coverage mode: $regression_dir/coverage_mode.txt" >&2
            exit 1
        fi
        echo "Regression results: $regression_dir"
        echo "Coverage mode: $coverage_mode"
    fi
    total=$((total + 1))
    echo "Running $line"
    if ! bash scripts/run_test.sh "--${coverage_mode}-coverage" --run-root "$regression_dir" "${args[@]}"; then
        echo "FAILED: $line" >&2
        failed=$((failed + 1))
    fi
done < "$list"

if [ "$total" -eq 0 ]; then
    echo "Regression list contains no tests: $list" >&2
    exit 1
fi
coverage_failed=0
if ! bash scripts/merge_regression_coverage.sh "$regression_dir"; then
    coverage_failed=1
fi
printf '\n%s\n' '========================================'
echo "Regression complete: $((total - failed))/$total passed"
echo "Regression results: $regression_dir"
if [ "$coverage_failed" -eq 0 ]; then
    echo "Merged coverage: $regression_dir/coverage.dat"
fi
echo '========================================'
if [ "$failed" -ne 0 ] || [ "$coverage_failed" -ne 0 ]; then
    exit 1
fi
