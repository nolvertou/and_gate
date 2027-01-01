class and_gate_directed_test extends and_gate_base_test;
    `uvm_component_utils(and_gate_directed_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function int unsigned expected_count();
        return and_gate_base_sequence::DIRECTED_COUNT;
    endfunction

    virtual function and_gate_base_sequence create_sequence();
        and_gate_directed_sequence seq = and_gate_directed_sequence::type_id::create("seq");
        return seq;
    endfunction
endclass
