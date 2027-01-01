#!/usr/bin/env bash
set -u -o pipefail

if [ "$#" -ne 1 ] || [ ! -d "$1" ]; then
    echo "Usage: bash scripts/merge_regression_coverage.sh <regression-directory>" >&2
    exit 1
fi

regression_dir=$1
coverage_files=()
shopt -s nullglob
for test_dir in "$regression_dir"/*/; do
    if [ ! -f "${test_dir}status.txt" ] ||
       ! IFS= read -r status < "${test_dir}status.txt"; then
        echo "Missing or unreadable test status: ${test_dir}status.txt" >&2
        exit 1
    fi
    case "$status" in
        PASS)
            if [ ! -s "${test_dir}coverage.dat" ]; then
                echo "Missing coverage data for passing test: ${test_dir}coverage.dat" >&2
                exit 1
            fi
            coverage_files+=("${test_dir}coverage.dat")
            ;;
        FAIL)
            echo "Skipping coverage from failed test: ${test_dir%/}"
            ;;
        *)
            echo "Invalid test status in ${test_dir}status.txt: $status" >&2
            exit 1
            ;;
    esac
done

if [ "${#coverage_files[@]}" -eq 0 ]; then
    echo "No passing tests with coverage in $regression_dir" >&2
    exit 1
fi
coverage_tmp=$(mktemp "$regression_dir/.coverage.XXXXXX") || exit 1
if ! verilator_coverage --write "$coverage_tmp" "${coverage_files[@]}"; then
    echo "Cannot merge regression coverage in $regression_dir" >&2
    rm -f "$coverage_tmp"
    exit 1
fi
if ! mv -f "$coverage_tmp" "$regression_dir/coverage.dat"; then
    echo "Cannot save merged coverage in $regression_dir" >&2
    rm -f "$coverage_tmp"
    exit 1
fi
