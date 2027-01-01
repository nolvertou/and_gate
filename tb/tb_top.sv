`timescale 1ns/1ps
module tb_top;
    import uvm_pkg::*;
    import and_gate_tb_pkg::*;

    bit clk = 0;
    longint unsigned clock_cycles = 0;
    always #5 clk = ~clk;
    always @(posedge clk) clock_cycles++;
    and_gate_if vif(clk);
    and_gate dut (.a_i(vif.a), .b_i(vif.b), .y_o(vif.y));
    and_gate_assertions assertions (.clk(clk), .sample_valid(vif.sample_valid), .a(vif.a), .b(vif.b), .y(vif.y));

    initial begin
        vif.a = '0;
        vif.b = '0;
        vif.sample_valid = 0;
        uvm_config_db#(virtual and_gate_if)::set(null, "uvm_test_top.env.agent", "vif", vif);
        run_test("and_gate_test");
    end

    initial begin
        string run_dir, waveform_file;
        if ($test$plusargs("WAVES")) begin
            if ($value$plusargs("RUN_DIR=%s", run_dir))
                waveform_file = {run_dir, "/and_gate.vcd"};
            else
                waveform_file = "build/and_gate.vcd";
            $dumpfile(waveform_file);
            $dumpvars(0, tb_top);
        end
    end

    initial begin
        #6000000;
        $fatal(1, "Test timed out");
    end

    final begin
        uvm_report_server server;
        $display("TB_CLOCK_CYCLES: %0d", clock_cycles);
        server = uvm_report_server::get_server();
        if (server.get_severity_count(UVM_ERROR) != 0 ||
            server.get_severity_count(UVM_FATAL) != 0)
            $fatal(1, "UVM reported errors");
    end
endmodule
