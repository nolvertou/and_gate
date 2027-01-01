#!/usr/bin/env bash
set -u -o pipefail

run_root=
simulator=./build/obj_dir/Vtb_top
coverage_mode=
default_run_root=test_run
while [ "$#" -gt 0 ]; do
    case "$1" in
        --functional-coverage|--code-coverage)
            if [ -n "$coverage_mode" ]; then
                echo "Specify a coverage mode only once." >&2
                exit 1
            fi
            coverage_mode=$1
            if [ "$coverage_mode" = --code-coverage ]; then
                default_run_root=test_run/code_coverage
                simulator=./build/code_coverage/Vtb_top
            else
                default_run_root=test_run/functional_coverage
            fi
            shift
            ;;
        --run-root)
            if [ "$#" -lt 2 ] || [ -z "$2" ] || [ -n "$run_root" ]; then
                echo "Specify one directory after --run-root." >&2
                exit 1
            fi
            run_root=$2
            shift 2
            ;;
        *) break ;;
    esac
done
run_root=${run_root:-$default_run_root}

test_name=and_gate_test
test_name_seen=0
for arg in "$@"; do
    case "$arg" in
        +UVM_TESTNAME=*)
            if [ "$test_name_seen" -ne 0 ]; then
                echo "Specify +UVM_TESTNAME only once." >&2
                exit 1
            fi
            test_name=${arg#'+UVM_TESTNAME='}
            test_name_seen=1
            ;;
        +RUN_DIR=*|+verilator+coverage+file+*)
            echo "Run and coverage paths are managed by the run script." >&2
            exit 1
            ;;
    esac
done

case "$test_name" in
    ""|*[!a-zA-Z0-9_]*|[0-9]*)
        echo "Invalid UVM test name: $test_name" >&2
        exit 1
        ;;
esac

mkdir -p "$run_root" || exit 1
version=1
shopt -s nullglob
for path in "${run_root}/${test_name}_"*; do
    suffix=${path##*/}
    suffix=${suffix#"$test_name"_}
    [[ $suffix =~ ^[0-9]+$ ]] || continue
    if [ "${#suffix}" -gt 18 ]; then
        echo "Run version is too large: $path" >&2
        exit 1
    fi
    number=$((10#$suffix))
    if [ "$number" -ge "$version" ]; then
        version=$((number + 1))
    fi
done

while :; do
    run_dir="${run_root}/${test_name}_${version}"
    if mkdir "$run_dir" 2>/dev/null; then
        break
    fi
    if [ -e "$run_dir" ] || [ -L "$run_dir" ]; then
        version=$((version + 1))
    else
        echo "Cannot create run directory: $run_dir" >&2
        exit 1
    fi
done

echo "Test results: $run_dir"
"$simulator" "+RUN_DIR=$run_dir" \
    "+verilator+coverage+file+$run_dir/coverage.dat" "$@" 2>&1 | tee "$run_dir/simulation.log"
pipeline_status=("${PIPESTATUS[@]}")
if [ "${pipeline_status[0]}" -eq 0 ] && [ "${pipeline_status[1]}" -eq 0 ]; then
    status=PASS
else
    status=FAIL
fi
if ! printf '%s\n' "$status" > "$run_dir/status.txt"; then
    echo "Cannot write test status: $run_dir/status.txt" >&2
    exit 1
fi
if [ "$status" = FAIL ]; then
    exit 1
fi
