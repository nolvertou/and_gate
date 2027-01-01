module and_gate_assertions (
    input logic clk,
    input logic sample_valid,
    input logic a,
    input logic b,
    input logic y
);
    a_y: assert property (
        @(posedge clk) sample_valid |-> (y == (a == 1'b1 && b == 1'b1))
    ) else $error("and_gate y mismatch");
endmodule
