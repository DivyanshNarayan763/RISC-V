module tb_branch_predictor;
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic [31:0] instr;

    int loop_branches = 0;
    int beq_branches = 0;
    bit saw_x1_final = 0;
    bit saw_x3 = 0;
    bit saw_x5 = 0;

    core_top dut(
        .clk(clk),
        .rst(rst),
        .instr(instr)
    );

    always #5 clk = ~clk;

    initial begin
        //Let instr_mem's initial $readmemh complete.
        #1;
        if($isunknown(dut.instr_mem_dut.mem[0]))
            $fatal(1, "ROM word 0 is X. Check that branch_predictor_test.mem is available to the simulator.");

        repeat(2) @(negedge clk);
        rst = 1'b0;

        repeat(100) @(negedge clk);

        if(loop_branches != 4 || beq_branches != 1 ||
           !saw_x1_final || !saw_x3 || !saw_x5)
            $fatal(1, "Incomplete: loop=%0d beq=%0d x1=%b x3=%b x5=%b",
                   loop_branches, beq_branches, saw_x1_final, saw_x3, saw_x5);

        $display("PASS: predictions, corrections, and wrong-path flush");
        $finish;
    end

    always @(negedge clk) begin
        if(!rst && ($isunknown(dut.pc) || $isunknown(instr)))
            $fatal(1, "Unknown fetch: pc=%h instr=%h", dut.pc, instr);
    end

    //Observe the branch and WB signals before this edge advances the pipeline.
    always @(posedge clk) begin
        if(!rst) begin
            if(dut.idex_branch_en && dut.idex_pc == 32'h0000000c) begin
                $display("loop=%0d predicted=%b actual=%b redirect=%b",
                         loop_branches, dut.idex_pred_taken,
                         dut.ex_branch_taken, dut.ex_redirect);

                case(loop_branches)
                    0, 1: begin
                        if(!dut.ex_branch_taken || dut.idex_pred_taken ||
                           !dut.ex_redirect || dut.ex_target != 32'h00000008)
                            $fatal(1, "Early loop branch failed");
                    end
                    2: begin
                        if(!dut.ex_branch_taken || !dut.idex_pred_taken ||
                           dut.ex_redirect)
                            $fatal(1, "Correct taken prediction failed");
                    end
                    3: begin
                        if(dut.ex_branch_taken || !dut.idex_pred_taken ||
                           !dut.ex_redirect || dut.ex_target != 32'h00000010)
                            $fatal(1, "Predicted-taken correction failed");
                    end
                    default: $fatal(1, "Loop ran too many times");
                endcase
                loop_branches++;
            end

            if(dut.idex_branch_en && dut.idex_pc == 32'h00000014) begin
                if(!dut.ex_branch_taken || dut.idex_pred_taken ||
                   !dut.ex_redirect || dut.ex_target != 32'h0000001c)
                    $fatal(1, "BEQ correction failed");
                beq_branches++;
            end

            if(dut.memwb_wr_en && dut.memwb_rd != 5'd0) begin
                case(dut.memwb_rd)
                    5'd1: if(dut.wb_data == 32'd4) saw_x1_final = 1'b1;
                    5'd3: begin
                        if(dut.wb_data != 32'd7) $fatal(1, "Wrong x3 value");
                        saw_x3 = 1'b1;
                    end
                    5'd4: $fatal(1, "Wrong-path instruction wrote x4");
                    5'd5: begin
                        if(dut.wb_data != 32'd9) $fatal(1, "Wrong x5 value");
                        saw_x5 = 1'b1;
                    end
                endcase
            end
        end
    end
endmodule