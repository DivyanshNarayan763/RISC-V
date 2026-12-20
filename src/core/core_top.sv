module core_top(
    input logic clk, rst,
    inout wire [31:0] gpio_pin,
    output logic [31:0] instr
);
    import alu_pkg::*;

    //IF and IF/ID
    logic [31:0] pc, ifid_instr, ifid_pc;
    logic [4:0] ifid_rs1, ifid_rs2;
    logic load_stall;
    logic ifid_pred_taken;

    //ID
    logic [31:0] rs1_data, rs2_data, immediate;    
    logic wr_en, use_imm, mem_wr_en, mem_to_reg;
    logic load_unsigned, branch_en, jal, jalr, lui, auipc; 
    logic uses_rs1, uses_rs2;
    logic [1:0] mem_size;
    alu_op_t alu_op;

    //ID/EX
    logic [31:0] idex_pc, idex_rs1_data, idex_rs2_data, idex_imm;
    logic [4:0] idex_rs1, idex_rs2, idex_rd;
    logic idex_wr_en, idex_use_imm, idex_mem_wr_en, idex_mem_to_reg;
    logic idex_load_unsigned, idex_jal, idex_jalr, idex_lui, idex_auipc;
    logic [1:0] idex_mem_size;
    logic idex_branch_en;
    logic [2:0] idex_funct3;
    logic idex_pred_taken;
    alu_op_t idex_alu_op;

    //EX and EX/MEM
    logic [31:0] forwarded_rs1_data, forwarded_rs2_data;
    logic [31:0] operand_b, alu_result, ex_writeback_data;
    logic [31:0] exmem_alu_result, exmem_store_data, exmem_writeback_data;
    logic [4:0] exmem_rd;
    logic exmem_wr_en, exmem_mem_to_reg, exmem_mem_wr_en;
    logic exmem_load_unsigned;
    logic [1:0] exmem_mem_size;
    logic ex_branch_taken, ex_redirect;
    logic [31:0] ex_target;     //for branch

    //MEM and MEM/WB
    logic [31:0] mem_rd_data, memwb_mem_data, memwb_ex_data;
    logic [4:0] memwb_rd;
    logic memwb_mem_to_reg, memwb_wr_en;

    //WB
    logic [31:0] wb_data;
    
    //branch prediction in IF:
    logic IF_branch_en, IF_predict_taken;
    logic [31:0] IF_branch_imm, IF_branch_target;
    
    logic update, actual_taken, predict_taken;

    //IF stage
    prog_counter pc_dut(
        .clk(clk),
        .rst(rst),
        .pc(pc),
        //.immediate(immediate),    redundant due to pipelining
        //.branch_taken(1'b0),       //Branch decision will move to EX
        //.jal(1'b0),
        //.jalr(1'b0),
        //.rd_data1(rd_data1),
        .load_stall(load_stall),
        .ex_redirect(ex_redirect),
        .ex_target(ex_target),
        .IF_branch_target(IF_branch_target),
        .IF_predict_taken(IF_predict_taken)
    );

    instr_mem instr_mem_dut(
        .pc(pc),
        .instr(instr)
    );
    
    branch_predictor branch_predictor_dut(
        .clk(clk),
        .rst(rst),
        .IF_pc(pc),
        .ex_pc(idex_pc),
        .update(update),
        .actual_taken(actual_taken),
        .predict_taken(predict_taken)
    );      

    //branch prediction calc in IF:
    assign IF_branch_en = (instr[6:0] == 7'b1100011);
    assign IF_branch_imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};     //immediate calc using B type encoding
    assign IF_predict_taken = predict_taken && IF_branch_en;
    assign IF_branch_target = pc + IF_branch_imm;   //to be passed to PC along with IF_predict_taken
    
    //IF/ID reg
    always_ff @(posedge clk) begin
        if(rst || ex_redirect) begin
            ifid_instr <= 32'h00000013;     //NOP: addi x0, x0, 0
            ifid_pc <= 32'b0;
            ifid_pred_taken <= 1'b0;
        end
        else if(!load_stall) begin
            ifid_instr <= instr;
            ifid_pc <= pc;
            ifid_pred_taken <= IF_predict_taken;
        end
    end

    //ID stage
    assign ifid_rs1 = ifid_instr[19:15];
    assign ifid_rs2 = ifid_instr[24:20];

    instr_decoder decoder_dut(
        .instr(ifid_instr),
        .wr_en(wr_en),
        .use_imm(use_imm),
        .alu_op(alu_op),
        .mem_wr_en(mem_wr_en),
        .mem_to_reg(mem_to_reg),
        .branch_en(branch_en),
        .jal(jal),
        .jalr(jalr),
        .lui(lui),
        .auipc(auipc),
        .load_unsigned(load_unsigned),
        .mem_size(mem_size),
        .uses_rs1(uses_rs1),
        .uses_rs2(uses_rs2)
    );

    imm_gen imm_gen_dut(
        .instr(ifid_instr),
        .immediate(immediate)
    );

    reg_file reg_file_dut(
        .clk(clk),
        .rst(rst),
        .wr_en(memwb_wr_en),
        .rd_addr1(ifid_rs1),
        .rd_addr2(ifid_rs2),
        .wr_addr(memwb_rd),
        .wr_data(wb_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    //Hold IF and ID when the load in EX produces a needed register
    assign load_stall = idex_mem_to_reg && (idex_rd != 5'b0) &&
                        ((uses_rs1 && idex_rd == ifid_rs1) ||
                         (uses_rs2 && idex_rd == ifid_rs2));

    //ID/EX reg
    always_ff @(posedge clk) begin
        if(rst || load_stall || ex_redirect) begin       //Insert a bubble on a load-use stall
            idex_pc <= 32'b0;
            idex_rs1_data <= 32'b0;
            idex_rs2_data <= 32'b0;
            idex_imm <= 32'b0;
            idex_rs1 <= 5'b0;
            idex_rs2 <= 5'b0;
            idex_rd <= 5'b0;
            idex_wr_en <= 1'b0;
            idex_use_imm <= 1'b0;
            idex_mem_wr_en <= 1'b0;
            idex_mem_to_reg <= 1'b0;
            idex_load_unsigned <= 1'b0;
            idex_mem_size <= 2'b10;
            idex_jal <= 1'b0;
            idex_jalr <= 1'b0;
            idex_lui <= 1'b0;
            idex_auipc <= 1'b0;
            idex_alu_op <= ALU_ADD;
            idex_branch_en <= 1'b0;
            idex_funct3 <= 3'b0;
            idex_pred_taken <= 1'b0;
        end
        else begin
            idex_pc <= ifid_pc;
            idex_rs1_data <= (memwb_wr_en && memwb_rd != 5'b0 && memwb_rd == ifid_rs1) ? wb_data : rs1_data;
            idex_rs2_data <= (memwb_wr_en && memwb_rd != 5'b0 && memwb_rd == ifid_rs2) ? wb_data : rs2_data;
            idex_imm <= immediate;
            idex_rs1 <= ifid_rs1;
            idex_rs2 <= ifid_rs2;
            idex_rd <= ifid_instr[11:7];
            idex_wr_en <= wr_en;
            idex_use_imm <= use_imm;
            idex_mem_wr_en <= mem_wr_en;
            idex_mem_to_reg <= mem_to_reg;
            idex_load_unsigned <= load_unsigned;
            idex_mem_size <= mem_size;
            idex_jal <= jal;
            idex_jalr <= jalr;
            idex_lui <= lui;
            idex_auipc <= auipc;
            idex_alu_op <= alu_op;
            idex_branch_en <= branch_en;
            idex_funct3 <= ifid_instr[14:12];
            idex_pred_taken <= ifid_pred_taken;
        end
    end

    //EX stage
    always_comb begin
        forwarded_rs1_data = idex_rs1_data;
        forwarded_rs2_data = idex_rs2_data;

        //Forward a ready result from EX/MEM
        if(exmem_wr_en && !exmem_mem_to_reg && exmem_rd != 5'b0) begin
            if(exmem_rd == idex_rs1)
                forwarded_rs1_data = exmem_writeback_data;
            if(exmem_rd == idex_rs2)
                forwarded_rs2_data = exmem_writeback_data;
        end

        //Otherwise, forward the older instruction's WB value
        if(memwb_wr_en && memwb_rd != 5'b0) begin
            if(memwb_rd == idex_rs1 &&
               !(exmem_wr_en && !exmem_mem_to_reg && exmem_rd == idex_rs1))
                forwarded_rs1_data = wb_data;

            if(memwb_rd == idex_rs2 &&
               !(exmem_wr_en && !exmem_mem_to_reg && exmem_rd == idex_rs2))
                forwarded_rs2_data = wb_data;
        end
    end
    
    always_comb begin
        ex_branch_taken = 1'b0;
        if(idex_branch_en) begin
            case(idex_funct3)
                3'b000: ex_branch_taken = (forwarded_rs1_data == forwarded_rs2_data);   //BEQ
                3'b001: ex_branch_taken = (forwarded_rs1_data != forwarded_rs2_data);   //BNE
                3'b100: ex_branch_taken = ($signed(forwarded_rs1_data) < $signed(forwarded_rs2_data));   //BLT
                3'b101: ex_branch_taken = ($signed(forwarded_rs1_data) >= $signed(forwarded_rs2_data));   //BGE
                3'b110: ex_branch_taken = (forwarded_rs1_data < forwarded_rs2_data);   //BLTU
                3'b111: ex_branch_taken = (forwarded_rs1_data >= forwarded_rs2_data);   //BGEU
                default: ex_branch_taken = 1'b0;
            endcase
       end
    end
    
    assign ex_redirect = (idex_branch_en &&(idex_pred_taken != ex_branch_taken)) || idex_jal || idex_jalr;
    assign ex_target = idex_jalr ? ((forwarded_rs1_data + idex_imm) & 32'hFFFF_FFFE) : (idex_jal || ex_branch_taken) ? (idex_pc + idex_imm) : (idex_pc + 32'd4);
    assign operand_b = idex_use_imm ? idex_imm : forwarded_rs2_data;

    ALU alu_dut(
        .operand_a(forwarded_rs1_data),
        .operand_b(operand_b),
        .alu_op(idex_alu_op),
        .result(alu_result)
    );

    assign ex_writeback_data = idex_lui ? idex_imm :
                               idex_auipc ? idex_pc + idex_imm :
                               (idex_jal || idex_jalr) ? idex_pc + 32'd4 :
                               alu_result;

    //EX/MEM reg
    always_ff @(posedge clk) begin
        if(rst) begin
            exmem_alu_result <= 32'b0;
            exmem_store_data <= 32'b0;
            exmem_writeback_data <= 32'b0;
            exmem_rd <= 5'b0;
            {exmem_wr_en, exmem_mem_wr_en, exmem_mem_to_reg} <= 3'b0;
            exmem_load_unsigned <= 1'b0;
            exmem_mem_size <= 2'b10;
        end
        else begin
            exmem_alu_result <= alu_result;
            exmem_store_data <= forwarded_rs2_data;
            exmem_writeback_data <= ex_writeback_data;
            exmem_rd <= idex_rd;
            {exmem_wr_en, exmem_mem_wr_en, exmem_mem_to_reg} <=
                {idex_wr_en, idex_mem_wr_en, idex_mem_to_reg};
            exmem_load_unsigned <= idex_load_unsigned;
            exmem_mem_size <= idex_mem_size;
        end
    end

    //address decoder for memory mapped GPIO
    logic DM_sel, GPIO_sel;
    assign DM_sel = (exmem_alu_result < 32'h0000_0400);  //1024 bytes for RAM
    assign GPIO_sel = (exmem_alu_result >= 32'h4000_0000) && (exmem_alu_result < 32'h4000_000C);
    
    logic [31:0] gpio_rd_data;
    
    gpio gpio_dut(
        .clk(clk),
        .rst(rst),
        .wr_en(exmem_mem_wr_en && GPIO_sel),
        .address(exmem_alu_result),
        .wr_data(exmem_store_data),
        .rd_data(gpio_rd_data),
        .gpio_pin(gpio_pin),
        .load_unsigned(exmem_load_unsigned),
        .mem_size(exmem_mem_size)
    );
    
    //MEM stage
    data_memory data_memory_dut(
        .clk(clk),
        .wr_en(exmem_mem_wr_en && DM_sel),
        .address(exmem_alu_result),
        .wr_data(exmem_store_data),
        .rd_data(mem_rd_data),
        .load_unsigned(exmem_load_unsigned),
        .mem_size(exmem_mem_size)
    );
    
    //MEM/WB reg
    always_ff @(posedge clk) begin
        if(rst) begin
            memwb_mem_data <= 32'b0;
            memwb_ex_data <= 32'b0;
            memwb_rd <= 5'b0;
            {memwb_wr_en, memwb_mem_to_reg} <= 2'b0;
        end
        else begin
            memwb_mem_data <= GPIO_sel ? gpio_rd_data : DM_sel ? mem_rd_data : 32'b0;
            memwb_ex_data <= exmem_writeback_data;
            memwb_rd <= exmem_rd;
            {memwb_wr_en, memwb_mem_to_reg} <=
                {exmem_wr_en, exmem_mem_to_reg};
        end
    end

    //WB stage
    assign wb_data = memwb_mem_to_reg ? memwb_mem_data : memwb_ex_data;
    
    assign update = idex_branch_en;
    assign actual_taken = ex_branch_taken;  
endmodule