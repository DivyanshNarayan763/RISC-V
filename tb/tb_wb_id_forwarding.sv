module tb_wb_id_bypass;
    logic clk = 1'b0;
    logic rst;
    logic [31:0] instr;

    integer errors = 0;
    integer stall_count = 0;
    integer branch_count = 0;
    logic [31:0] seen_rd = 32'b0;

    core_top dut(
        .clk(clk),
        .rst(rst),
        .instr(instr)
    );

    always #5 clk = ~clk;

    always @(negedge clk) begin
        if(!rst) begin
            if(dut.load_stall)
                stall_count = stall_count + 1;

            //The branch at PC 0x4c must compare x8 = 1 against x0 = 0
            if(dut.idex_branch_en && dut.idex_pc == 32'h0000_004c) begin
                branch_count = branch_count + 1;

                if(dut.ex_branch_taken !== 1'b0) begin
                    $error("BEQ at PC 0x4c was incorrectly taken");
                    errors = errors + 1;
                end
            end

            if(dut.memwb_wr_en && dut.memwb_rd != 5'd0) begin
                seen_rd[dut.memwb_rd] = 1'b1;

                case(dut.memwb_rd)
                    5'd1:  if(dut.wb_data !== 32'd37) errors = errors + 1;
                    5'd2:  if(dut.wb_data !== 32'd42) errors = errors + 1;
                    5'd3:  if(dut.wb_data !== 32'd9)  errors = errors + 1;
                    5'd4:  if(dut.wb_data !== 32'd51) errors = errors + 1;
                    5'd5:  if(dut.wb_data !== 32'd91) errors = errors + 1;
                    5'd6:  if(dut.wb_data !== 32'd91) errors = errors + 1;
                    5'd7:  if(dut.wb_data !== 32'd92) errors = errors + 1;
                    5'd8:  if(dut.wb_data !== 32'd1)  errors = errors + 1;
                    5'd9:  if(dut.wb_data !== 32'd77) errors = errors + 1;
                    5'd10: if(dut.wb_data !== 32'd3)  errors = errors + 1;
                    default: begin
                        $error("Unexpected writeback to x%0d", dut.memwb_rd);
                        errors = errors + 1;
                    end
                endcase
            end
        end
    end

    initial begin
        rst = 1'b1;
        repeat(2) @(negedge clk);
        rst = 1'b0;

        repeat(55) @(posedge clk);
        @(negedge clk);

        if(dut.data_memory_dut.data_mem[0] !== 32'd91) begin
            $error("Stored word = %h, expected 0000005b",
                   dut.data_memory_dut.data_mem[0]);
            errors = errors + 1;
        end

        for(int i = 1; i <= 10; i++) begin
            if(!seen_rd[i]) begin
                $error("Expected writeback to x%0d was not observed", i);
                errors = errors + 1;
            end
        end

        if(branch_count != 1) begin
            $error("Expected to check the BEQ once; checked %0d times",
                   branch_count);
            errors = errors + 1;
        end

        if(stall_count != 0) begin
            $error("Unexpected load-use stalls: %0d", stall_count);
            errors = errors + 1;
        end

        if(errors == 0)
            $display("PASS: WB-to-ID bypass for rs1, rs2, store, load, branch, and x0");
        else
            $fatal(1, "FAIL: %0d checks failed", errors);

        $finish;
    end
endmodule