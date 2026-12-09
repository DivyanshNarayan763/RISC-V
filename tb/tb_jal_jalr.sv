module tb_jump;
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

        wait (dut.pc == 32'd32);

        if (dut.reg_file_dut.mem[5] !== 32'd8)
            $fatal(1, "FAIL: JAL should write return address 8 to x5");

        if (dut.reg_file_dut.mem[6] !== 32'd20)
            $fatal(1, "FAIL: JALR should write return address 20 to x6");

        if (dut.reg_file_dut.mem[10] !== 32'd0 ||
            dut.reg_file_dut.mem[11] !== 32'd0)
            $fatal(1, "FAIL: a skipped instruction executed");

        if (dut.reg_file_dut.mem[12] !== 32'd42)
            $fatal(1, "FAIL: jump target did not execute");

        $display("PASS: JAL, JALR, return addresses, and skipped instructions");
        $finish;
    end

    initial begin
        #500;
        $fatal(1, "FAIL: PC never reached 32");
    end

    initial begin
        $monitor("time=%0t pc=%0d instr=%h jal=%b jalr=%b",
                 $time, dut.pc, instr, dut.jal, dut.jalr);
    end
endmodule