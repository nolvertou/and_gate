class and_gate_driver extends uvm_driver #(and_gate_item);
    `uvm_component_utils(and_gate_driver)
    virtual and_gate_if.driver vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual and_gate_if.driver)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Driver did not receive the interface")
    endfunction

    task run_phase(uvm_phase phase);
        and_gate_item item;
        forever begin
            seq_item_port.get_next_item(item);
            @(vif.driver_cb);
            vif.driver_cb.a <= item.a;
            vif.driver_cb.b <= item.b;
            vif.driver_cb.sample_valid <= 1'b1;
            @(posedge vif.clk);
            vif.sample_valid <= 1'b0;
            seq_item_port.item_done();
        end
    endtask
endclass
