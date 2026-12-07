module core_tb;
    logic clk = 0;
    logic rst;
    logic [31:0] instr;

    core_top dut(
        .clk(clk),
        .rst(rst),
        .instr(instr)
    );

    always #5 clk = ~clk;

    initial begin
        rst = 1;

        @(posedge clk);
        #1;
        rst = 0;

        @(posedge clk);
        #1;
        if(dut.reg_file_dut.mem[1] !== 32'd5)
            $fatal(1, "x1 failed: expected 5, got %0d", dut.reg_file_dut.mem[1]);
        $display("PASS: x1 = 5");

        @(posedge clk);
        #1;
        if(dut.reg_file_dut.mem[2] !== 32'd7)
            $fatal(1, "x2 failed: expected 7, got %0d", dut.reg_file_dut.mem[2]);
        $display("PASS: x2 = 7");

        @(posedge clk);
        #1;
        if(dut.reg_file_dut.mem[3] !== 32'd12)
            $fatal(1, "x3 failed: expected 12, got %0d", dut.reg_file_dut.mem[3]);
        $display("PASS: x3 = 12");

        $finish;
    end
endmodule