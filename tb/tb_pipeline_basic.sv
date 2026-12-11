module tb_pipeline_basic;
    logic clk = 0;
    logic rst = 1;
    logic [31:0] instr;
    logic [4:0] seen = 5'b0;

    core_top dut(
        .clk(clk),
        .rst(rst),
        .instr(instr)
    );

    always #5 clk = ~clk;

    initial begin
        repeat (2) @(posedge clk);
        #1 rst = 0;

        repeat (15) begin
            @(negedge clk);

            if (dut.memwb_wr_en) begin
                case (dut.memwb_rd)
                    5'd1: begin
                        if (dut.wb_data !== 32'd5) $fatal(1, "x1 WB = %h", dut.wb_data);
                        seen[0] = 1'b1;
                    end
                    5'd2: begin
                        if (dut.wb_data !== 32'd9) $fatal(1, "x2 WB = %h", dut.wb_data);
                        seen[1] = 1'b1;
                    end
                    5'd3: begin
                        if (dut.wb_data !== 32'd13) $fatal(1, "x3 WB = %h", dut.wb_data);
                        seen[2] = 1'b1;
                    end
                    5'd4: begin
                        if (dut.wb_data !== 32'd17) $fatal(1, "x4 WB = %h", dut.wb_data);
                        seen[3] = 1'b1;
                    end
                    5'd5: begin
                        if (dut.wb_data !== 32'd21) $fatal(1, "x5 WB = %h", dut.wb_data);
                        seen[4] = 1'b1;
                    end
                endcase
            end
        end

        if (seen !== 5'b11111)
            $fatal(1, "Missing register writebacks: seen = %b", seen);

        if (dut.data_memory_dut.data_mem[16] !== 32'd21)
            $fatal(1, "Store result = %h, expected 00000015",
                   dut.data_memory_dut.data_mem[16]);

        $display("PASS: five writebacks and SW through pipeline");
        $finish;
    end
endmodule