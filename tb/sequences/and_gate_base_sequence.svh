class and_gate_base_sequence extends uvm_sequence #(and_gate_item);
    `uvm_object_utils(and_gate_base_sequence)
    localparam int DIRECTED_COUNT = 4;
    localparam int RANDOM_COUNT = 256;

    function new(string name = "and_gate_base_sequence");
        super.new(name);
    endfunction

    task send(input bit [1:0] vector);
        and_gate_item item;
        item = and_gate_item::type_id::create("item");
        start_item(item);
        {item.a, item.b} = vector;
        finish_item(item);
    endtask

    task send_directed();
        for (int v = 0; v < 4; v++) send(2'(v));
    endtask

    task send_random();
        repeat (RANDOM_COUNT) send(2'($urandom));
    endtask
endclass
