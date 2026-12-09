module tb_sort;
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

        // Wait until the program reaches its final instruction.
        wait (dut.pc == 32'd76);

        if (dut.data_memory_dut.data_mem[0] !== 32'd3 ||
            dut.data_memory_dut.data_mem[1] !== 32'd6 ||
            dut.data_memory_dut.data_mem[2] !== 32'd9)
            $fatal(1, "FAIL: memory is not sorted");

        $display("PASS: memory contains 3, 6, 9");
        $finish;
    end

    initial begin
        #2000;
        $fatal(1, "FAIL: sort did not finish");
    end
endmodule