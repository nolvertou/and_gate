#!/usr/bin/env bash
set -u -o pipefail

if [ "$#" -gt 1 ]; then
    echo "Usage: bash scripts/report_regression.sh [regression-directory]" >&2
    exit 1
fi

regression_dir=${1:-.}
if [ ! -d "$regression_dir" ] || [ ! -r "$regression_dir" ]; then
    echo "Cannot read regression directory: $regression_dir" >&2
    exit 1
fi

report_tmp=$(mktemp "$regression_dir/.summary.XXXXXX") || exit 1
buckets_tmp=$(mktemp "$regression_dir/.buckets.XXXXXX") || {
    rm -f "$report_tmp"
    exit 1
}
trap 'rm -f "$report_tmp" "$buckets_tmp"' EXIT

printf '%-32s %-12s %s\n' 'TEST RUN' 'STATUS' 'CYCLES' > "$report_tmp" || exit 1
count=0
shopt -s nullglob
for test_dir in "$regression_dir"/*/; do
    [ -d "$test_dir" ] || continue
    test_name=${test_dir%/}
    test_name=${test_name##*/}
    status=INCOMPLETE
    if [ -f "${test_dir}status.txt" ]; then
        IFS= read -r saved_status < "${test_dir}status.txt" || {
            echo "Cannot read test status: ${test_dir}status.txt" >&2
            exit 1
        }
        case "$saved_status" in
            PASS|FAIL) status=$saved_status ;;
            *) echo "Invalid test status in ${test_dir}status.txt: $saved_status" >&2; exit 1 ;;
        esac
    fi
    cycles=-
    if [ -f "${test_dir}simulation.log" ]; then
        cycles=$(awk '/^TB_CLOCK_CYCLES: [0-9]+$/ { value = $2 } END { if (value != "") print value; else print "-" }' \
            "${test_dir}simulation.log") || exit 1
    fi
    printf '%-32s %-12s %s\n' "$test_name" "$status" "$cycles" >> "$report_tmp" || exit 1
    count=$((count + 1))

    if [ "$status" = FAIL ]; then
        signatures=
        if [ -f "${test_dir}simulation.log" ]; then
            signatures=$(awk '
                /^UVM_(ERROR|FATAL)[[:space:]]/ {
                    severity = $1
                    if (match($0, /\[[^][]+\]/)) {
                        id = substr($0, RSTART + 1, RLENGTH - 2)
                        signature = severity "/" id
                        if (!seen[signature]++) print signature
                    }
                }
            ' "${test_dir}simulation.log") || exit 1
        fi
        if [ -z "$signatures" ]; then
            signatures=SIMULATOR_OR_RUN_FAILURE
        fi
        while IFS= read -r signature; do
            printf '%s\t%s\n' "$signature" "$test_name" >> "$buckets_tmp" || exit 1
        done <<< "$signatures"
    elif [ "$status" = INCOMPLETE ]; then
        printf 'INCOMPLETE\t%s\n' "$test_name" >> "$buckets_tmp" || exit 1
    fi
done

if [ "$count" -eq 0 ]; then
    echo "No test run directories found in $regression_dir" >&2
    exit 1
fi
printf '\nFailure buckets:\n' >> "$report_tmp" || exit 1
if [ -s "$buckets_tmp" ]; then
    LC_ALL=C sort "$buckets_tmp" | awk -F '\t' '
        $1 != previous { if (NR > 1) print ""; print $1 ":"; previous = $1 }
        { print "  " $2 }
    ' >> "$report_tmp" || exit 1
else
    printf '  None\n' >> "$report_tmp" || exit 1
fi

if ! mv -f "$report_tmp" "$regression_dir/summary.txt"; then
    echo "Cannot write regression report: $regression_dir/summary.txt" >&2
    exit 1
fi
