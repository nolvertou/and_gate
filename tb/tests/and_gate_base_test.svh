class and_gate_base_test extends uvm_test;
    `uvm_component_utils(and_gate_base_test)
    and_gate_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        uvm_config_db#(int unsigned)::set(this, "env.scoreboard", "expected_count",
                                          expected_count());
        env = and_gate_env::type_id::create("env", this);
    endfunction

    virtual function int unsigned expected_count();
        return and_gate_base_sequence::DIRECTED_COUNT + and_gate_base_sequence::RANDOM_COUNT;
    endfunction

    virtual function and_gate_base_sequence create_sequence();
        and_gate_sequence seq = and_gate_sequence::type_id::create("seq");
        return seq;
    endfunction

    task run_phase(uvm_phase phase);
        and_gate_base_sequence seq;
        if (env.agent.get_is_active() != UVM_ACTIVE)
            `uvm_fatal("INACTIVE", "Tests require an active agent")
        phase.raise_objection(this);
        seq = create_sequence();
        seq.start(env.agent.sequencer);
        wait (env.scoreboard.checked >= expected_count());
        @(negedge env.agent.vif.clk);
        #1ps;
        phase.drop_objection(this);
    endtask
endclass
