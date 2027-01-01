# Set the UVM installation and project roots for the current directory.
alias uvm_setup='export UVM_HOME="$HOME/uvm-core" WORKAREA="$PWD" MODEL_ROOT="$PWD"'
# Build the current project's UVM testbench.
alias uvm_build='make build'
# Build and run the current project's default simulation.
alias uvm_run='make run'
# Build and run the current project's default test.
alias uvm_test='make test'
# Remove the current project's build output.
alias uvm_clean='make clean'
# Run the current project's functional coverage target.
alias cov_functional='make functional-coverage'
# Run the current project's code coverage target.
alias cov_code='make code-coverage'

# Report coverage from the current directory or specified files.
cov_report() {
    if [ "$#" -eq 0 ]; then
        verilator_coverage --report summary,hier coverage.dat
    else
        verilator_coverage --report summary,hier "$@"
    fi
}

# Run the level-0 regression with functional coverage.
alias regress_level0_functional='make regression REGRESSION_LIST=regress/level0.list COVERAGE=functional'
# Run the level-0 regression with RTL code coverage.
alias regress_level0_code='make regression REGRESSION_LIST=regress/level0.list COVERAGE=code'
