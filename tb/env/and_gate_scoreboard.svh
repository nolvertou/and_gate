class and_gate_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(and_gate_scoreboard)
    uvm_analysis_imp #(and_gate_item, and_gate_scoreboard) input_port;
    uvm_analysis_port #(and_gate_item) validated;
    and_gate_ref_model ref_model;
    int unsigned checked;
    int unsigned expected_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        input_port = new("input_port", this);
        validated = new("validated", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ref_model = and_gate_ref_model::type_id::create("ref_model");
        if (!uvm_config_db#(int unsigned)::get(this, "", "expected_count", expected_count))
            `uvm_fatal("CONFIG", "Missing expected transaction count")
    endfunction

    function void write(and_gate_item item);
        logic expected_y;
        ref_model.predict(item, expected_y);
        if ($isunknown({item.a, item.b}) ||
            item.y !== expected_y)
            `uvm_error("MISMATCH", $sformatf("a=%h b=%h got y=%h expected y=%h",
                item.a, item.b, item.y, expected_y))
        else
            validated.write(item);
        checked++;
    endfunction

    function void check_phase(uvm_phase phase);
        super.check_phase(phase);
        if (checked != expected_count)
            `uvm_error("INCOMPLETE", $sformatf("Checked %0d/%0d transactions", checked, expected_count))
        else
            `uvm_info("SCOREBOARD", $sformatf("Checked %0d transactions", checked), UVM_LOW)
    endfunction
endclass
