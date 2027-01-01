package and_gate_tb_pkg;
    timeunit 1ns;
    timeprecision 1ps;

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    `include "agent/and_gate_item.svh"
    `include "sequences/and_gate_base_sequence.svh"
    `include "sequences/and_gate_sequence.svh"
    `include "sequences/and_gate_directed_sequence.svh"
    `include "sequences/and_gate_random_sequence.svh"
    `include "agent/and_gate_driver.svh"
    `include "agent/and_gate_monitor.svh"
    `include "agent/and_gate_agent.svh"
    `include "env/and_gate_ref_model.svh"
    `include "env/and_gate_scoreboard.svh"
`ifndef CODE_COVERAGE
    `include "env/and_gate_coverage.svh"
`endif
    `include "env/and_gate_tracker.svh"
    `include "env/and_gate_env.svh"
    `include "tests/and_gate_base_test.svh"
    `include "tests/and_gate_test.svh"
    `include "tests/and_gate_directed_test.svh"
    `include "tests/and_gate_random_test.svh"
endpackage
