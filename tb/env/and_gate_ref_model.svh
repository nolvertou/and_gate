class and_gate_ref_model extends uvm_object;
    `uvm_object_utils(and_gate_ref_model)

    function new(string name = "and_gate_ref_model");
        super.new(name);
    endfunction

    virtual function void predict(and_gate_item item,
                                output logic y);
        y = item.a && item.b;
    endfunction
endclass
