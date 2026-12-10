module tb_hw_byte_loadstore;
    logic clk = 0;
    logic rst = 1;
    logic [31:0] instr;
    int errors = 0;

    core_top dut(
        .clk(clk),
        .rst(rst),
        .instr(instr)
    );

    always #5 clk = ~clk;

    task automatic check_load(
        input logic [31:0] expected_instr,
        input logic [31:0] expected_data
    );
        if (instr !== expected_instr) begin
            $error("PC=%h: instruction %h, expected %h",
                   dut.pc, instr, expected_instr);
            errors++;
        end
        if (dut.writeback_data !== expected_data) begin
            $error("PC=%h: load result %h, expected %h",
                   dut.pc, dut.writeback_data, expected_data);
            errors++;
        end
    endtask

    task automatic check_memory(input logic [31:0] expected_data);
        if (dut.data_memory_dut.data_mem[16] !== expected_data) begin
            $error("Memory word = %h, expected %h",
                   dut.data_memory_dut.data_mem[16], expected_data);
            errors++;
        end
    endtask

    initial begin
        repeat (2) @(posedge clk);
        #1 rst = 0;

        // Each loop iteration checks the instruction at the current PC,
        // executes it at the rising edge, then moves to the next instruction.
        for (int i = 0; i < 18; i++) begin
            #1;
            case (i)
                3:  check_load(32'h00008183, 32'hFFFFFF80); // LB
                4:  check_load(32'h0000C203, 32'h00000080); // LBU
                5:  check_load(32'h00009283, 32'hFFFFFF80); // LH
                6:  check_load(32'h0000D303, 32'h0000FF80); // LHU
                7:  check_load(32'h0000A383, 32'hFFFFFF80); // LW
                10: check_load(32'h0000A483, 32'hFFFF1280); // LW after SB
                13: check_load(32'h0000A583, 32'h01231280); // LW after SH
                14: check_load(32'h00308603, 32'h00000001); // LB, byte 3
                15: check_load(32'h0030C683, 32'h00000001); // LBU
                16: check_load(32'h00209703, 32'h00000123); // LH, upper half
                17: check_load(32'h0020D783, 32'h00000123); // LHU
            endcase

            @(posedge clk);
            #1;
            case (i)
                2:  check_memory(32'hFFFFFF80); // SW
                9:  check_memory(32'hFFFF1280); // SB
                12: check_memory(32'h01231280); // SH
            endcase

            @(negedge clk);
        end

        if (errors == 0) $display("PASS: all load/store checks");
        else $fatal(1, "FAIL: %0d checks failed", errors);
        $finish;
    end
endmodule