interface and_gate_if(input logic clk);
    logic a;
    logic b;
    logic y;
    logic sample_valid;

    clocking driver_cb @(negedge clk);
        default output #0;
        output a, b, sample_valid;
    endclocking

    clocking monitor_cb @(posedge clk);
        default input #1step;
        input a, b, y, sample_valid;
    endclocking

    modport driver(clocking driver_cb, input clk, output sample_valid);
    modport monitor(clocking monitor_cb);
endinterface
