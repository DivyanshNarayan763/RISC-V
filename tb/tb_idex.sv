module tb_idex;
    logic clk = 0;
    logic rst = 1;
    logic [31:0] instr;

    core_top dut(
        .clk(clk),
        .rst(rst),
        .instr(instr)
    );

    always #5 clk = ~clk;

    task automatic check_capture(input logic [31:0] expected_instr);
        logic [31:0] old_pc, old_rs1_data, old_rs2_data, old_imm;
        logic [4:0] old_rs1, old_rs2, old_rd;
        logic old_wr_en, old_use_imm;
        alu_pkg::alu_op_t old_alu_op;

        if (instr !== expected_instr)
            $fatal(1, "Fetched %h, expected %h at PC=%h",
                   instr, expected_instr, dut.pc);

        old_pc = dut.pc;
        old_rs1_data = dut.rd_data1;
        old_rs2_data = dut.rd_data2;
        old_imm = dut.immediate;
        old_rs1 = instr[19:15];
        old_rs2 = instr[24:20];
        old_rd = instr[11:7];
        old_wr_en = dut.wr_en;
        old_use_imm = dut.use_imm;
        old_alu_op = dut.alu_op;

        @(posedge clk);
        #1;

        if (dut.idex_pc !== old_pc ||
            dut.idex_rs1_data !== old_rs1_data ||
            dut.idex_rs2_data !== old_rs2_data ||
            dut.idex_imm !== old_imm ||
            dut.idex_rs1 !== old_rs1 ||
            dut.idex_rs2 !== old_rs2 ||
            dut.idex_rd !== old_rd ||
            dut.idex_wr_en !== old_wr_en ||
            dut.idex_use_imm !== old_use_imm ||
            dut.idex_alu_op !== old_alu_op)
            $fatal(1, "ID/EX capture mismatch for instruction %h", expected_instr);

        @(negedge clk);
    endtask

    initial begin
        repeat (2) @(posedge clk);
        #1 rst = 0;
        @(negedge clk);

        check_capture(32'h00500093);
        check_capture(32'h00900113);
        check_capture(32'h002081b3);
        check_capture(32'h0011a233);

        $display("PASS: ID/EX captured PC, operands, register numbers, immediate, and controls");
        $finish;
    end
endmodule