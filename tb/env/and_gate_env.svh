class and_gate_env extends uvm_env;
    `uvm_component_utils(and_gate_env)
    and_gate_agent agent;
    and_gate_scoreboard scoreboard;
`ifndef CODE_COVERAGE
    and_gate_coverage coverage;
`endif
    and_gate_tracker tracker;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent = and_gate_agent::type_id::create("agent", this);
        scoreboard = and_gate_scoreboard::type_id::create("scoreboard", this);
`ifndef CODE_COVERAGE
        coverage = and_gate_coverage::type_id::create("coverage", this);
`endif
        tracker = and_gate_tracker::type_id::create("tracker", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.observed.connect(scoreboard.input_port);
        agent.observed.connect(tracker.analysis_export);
`ifndef CODE_COVERAGE
        scoreboard.validated.connect(coverage.analysis_export);
`endif
    endfunction
endclass
