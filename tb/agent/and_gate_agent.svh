class and_gate_agent extends uvm_agent;
    `uvm_component_utils(and_gate_agent)
    virtual and_gate_if vif;
    uvm_sequencer #(and_gate_item) sequencer;
    and_gate_driver driver;
    and_gate_monitor monitor;
    uvm_analysis_port #(and_gate_item) observed;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        observed = new("observed", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual and_gate_if)::get(this, "", "vif", vif) || vif == null)
            `uvm_fatal("NOVIF", "Agent did not receive the interface")
        uvm_config_db#(virtual and_gate_if.monitor)::set(this, "monitor", "vif", vif);
        monitor = and_gate_monitor::type_id::create("monitor", this);
        if (get_is_active() == UVM_ACTIVE) begin
            uvm_config_db#(virtual and_gate_if.driver)::set(this, "driver", "vif", vif);
            sequencer = uvm_sequencer#(and_gate_item)::type_id::create("sequencer", this);
            driver = and_gate_driver::type_id::create("driver", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
        monitor.observed.connect(observed);
    endfunction
endclass
