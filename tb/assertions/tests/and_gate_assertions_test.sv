`timescale 1ns/1ps

module and_gate_assertions_test;
    logic clk = 0;
    logic sample_valid = 0;
    logic a;
    logic b;
    logic y;
    logic mask_y = '0;
    string test_case;

    always #5 clk = ~clk;

    and_gate dut (.a_i(a), .b_i(b), .y_o(y));
    and_gate_assertions assertion_checker (.clk(clk), .sample_valid(sample_valid), .a(a), .b(b), .y(y ^ mask_y));

    initial begin
        if (!$value$plusargs("CASE=%s", test_case))
            $fatal(1, "Missing assertion test case");
        case (test_case)
            "good", "invalid": ;
            "fault_y": mask_y = 1'(1);
            default: $fatal(1, "Unknown assertion test case: %s", test_case);
        endcase
        // The invalid case corrupts every output while sampling stays disabled.
        if (test_case == "invalid") begin
            mask_y = '1;
        end
        for (int v = 0; v < 4; v += 1) begin
            @(negedge clk);
            {a, b} = 2'(v);
            sample_valid = (test_case != "invalid");
        end
        @(negedge clk);
        $finish;
    end
endmodule
