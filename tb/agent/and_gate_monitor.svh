class and_gate_monitor extends uvm_monitor;
    `uvm_component_utils(and_gate_monitor)
    virtual and_gate_if.monitor vif;
    uvm_analysis_port #(and_gate_item) observed;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        observed = new("observed", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual and_gate_if.monitor)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Monitor did not receive the interface")
    endfunction

    task run_phase(uvm_phase phase);
        and_gate_item item;
        forever begin
            @(vif.monitor_cb);
            if (vif.monitor_cb.sample_valid) begin
                item = and_gate_item::type_id::create("item");
                item.a = vif.monitor_cb.a;
                item.b = vif.monitor_cb.b;
                item.y = vif.monitor_cb.y;
                observed.write(item);
            end
        end
    endtask
endclass
