class and_gate_item extends uvm_sequence_item;
    `uvm_object_utils(and_gate_item)
    logic a;
    logic b;
    logic y;

    function new(string name = "and_gate_item");
        super.new(name);
    endfunction
endclass
