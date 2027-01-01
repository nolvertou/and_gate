class and_gate_sequence extends and_gate_base_sequence;
    `uvm_object_utils(and_gate_sequence)

    function new(string name = "and_gate_sequence");
        super.new(name);
    endfunction

    task body();
        send_directed();
        send_random();
    endtask
endclass
