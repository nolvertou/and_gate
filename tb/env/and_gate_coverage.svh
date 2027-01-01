class and_gate_coverage extends uvm_subscriber #(and_gate_item);
    `uvm_component_utils(and_gate_coverage)
    covergroup operations with function sample(bit a, bit b, bit y);
        option.per_instance = 1;
        cp_a: coverpoint a {
            bins v0 = {0};
            bins v1 = {1};
        }
        cp_b: coverpoint b {
            bins v0 = {0};
            bins v1 = {1};
        }
        cp_y: coverpoint y {
            bins v0 = {0};
            bins v1 = {1};
        }
        cp_all_inputs: coverpoint {a, b} {
            bins v0 = {0};
            bins v1 = {1};
            bins v2 = {2};
            bins v3 = {3};
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        operations = new;
    endfunction

    function void write(and_gate_item item);
        operations.sample(item.a, item.b, item.y);
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COVERAGE", $sformatf("Validated functional coverage: %0.2f%%",
                                       operations.get_inst_coverage()), UVM_LOW)
    endfunction
endclass
