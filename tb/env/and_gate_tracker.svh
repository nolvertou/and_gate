class and_gate_tracker extends uvm_subscriber #(and_gate_item);
    `uvm_component_utils(and_gate_tracker)
    string tracker_file;
    int file_handle;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        string run_dir;
        super.build_phase(phase);
        if ($value$plusargs("RUN_DIR=%s", run_dir))
            tracker_file = {run_dir, "/and_gate_tracker.trk"};
        else
            tracker_file = "build/and_gate_tracker.trk";
        file_handle = $fopen(tracker_file, "w");
        if (file_handle == 0)
            `uvm_fatal("TRACKER", $sformatf("Cannot open %s", tracker_file))
        $fdisplay(file_handle, "time_ns\ta\tb\ty");
        check_file_error();
    endfunction

    function void write(and_gate_item item);
        $fdisplay(file_handle, "%0.3f\t%h\t%h\t%h",
                  $realtime, item.a, item.b, item.y);
        check_file_error();
    endfunction

    function void check_file_error();
        string message;
        if ($ferror(file_handle, message) != 0)
            `uvm_fatal("TRACKER", $sformatf("Cannot write %s: %s", tracker_file, message))
    endfunction

    function void final_phase(uvm_phase phase);
        super.final_phase(phase);
        $fflush(file_handle);
        check_file_error();
        $fclose(file_handle);
    endfunction
endclass
