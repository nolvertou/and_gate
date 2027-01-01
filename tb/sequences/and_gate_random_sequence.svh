class and_gate_random_sequence extends and_gate_base_sequence;
    `uvm_object_utils(and_gate_random_sequence)

    function new(string name = "and_gate_random_sequence");
        super.new(name);
    endfunction

    task body();
        send_random();
    endtask
endclass
