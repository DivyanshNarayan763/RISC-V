module tb_lui_auipc;
    logic clk = 0;
    logic rst = 1;
    logic [31:0] instr;

    core_top dut (
        .clk(clk),
        .rst(rst),
        .instr(instr)
    );

    always #5 clk = ~clk;

    initial begin
        repeat (2) @(negedge clk);
        rst = 0;

        wait (dut.pc == 32'd16);

        if (dut.reg_file_dut.mem[5] !== 32'h1234_5000)
            $fatal(1, "FAIL: LUI result");

        if (dut.reg_file_dut.mem[6] !== 32'h0000_1004)
            $fatal(1, "FAIL: AUIPC result at PC 4");

        if (dut.reg_file_dut.mem[7] !== 32'hFFFF_F008)
            $fatal(1, "FAIL: AUIPC result at PC 8");

        if (dut.reg_file_dut.mem[8] !== 32'h1234_5001)
            $fatal(1, "FAIL: ADDI after LUI");

        $display("PASS: LUI and AUIPC");
        $finish;
    end

    initial begin
        #500;
        $fatal(1, "FAIL: PC never reached 16");
    end
endmodule