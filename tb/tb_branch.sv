module tb_branch;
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

        repeat (5) @(negedge clk);

        if (dut.reg_file_dut.mem[3] !== 32'd0)
            $fatal(1, "FAIL: skipped instruction wrote x3");

        if (dut.reg_file_dut.mem[4] !== 32'd42)
            $fatal(1, "FAIL: x4 should be 42");

        $display("PASS: BEQ skipped x3 write and executed x4 write");
        $finish;
    end

    initial begin
        $monitor("time=%0t pc=%0d instr=%h branch_taken=%b",
                 $time, dut.pc, instr, dut.branch_taken);
    end
endmodule