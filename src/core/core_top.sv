module core_top(
    input logic clk, rst,
    output logic [31:0] instr
);
    import alu_pkg::*;

    logic [31:0] pc;
    logic [31:0] rd_data1, rd_data2;
    logic [31:0] immediate, operand_b, alu_result, mem_rd_data;
    logic wr_en, use_imm;
    alu_op_t alu_op;
    
    logic mem_wr_en, mem_to_reg;
    logic [31:0] ex_writeback_data;     //ex->execute stage
    logic load_unsigned;
    logic [1:0] mem_size;
    
    //IF/ID reg
    logic [31:0] ifid_instr, ifid_pc;
    
    //ID/EX reg
    logic [31:0] idex_pc, idex_rs1_data, idex_rs2_data, idex_imm;
    logic [4:0] idex_rs1, idex_rs2, idex_rd;
    logic idex_wr_en, idex_use_imm, idex_mem_wr_en, idex_mem_to_reg;
    logic idex_load_unsigned, idex_jal, idex_jalr, idex_lui, idex_auipc;
    logic [1:0] idex_mem_size;
    alu_op_t idex_alu_op;
    
    //EX/MEM reg
    logic [31:0] exmem_alu_result, exmem_store_data;    //exmem_store_data captures idex_rs2_data which captures rd2_data from non pipelined version
    logic [4:0] exmem_rd;
    logic exmem_wr_en, exmem_mem_to_reg, exmem_mem_wr_en;
    logic exmem_load_unsigned;
    logic [1:0] exmem_mem_size;
    logic [31:0] exmem_writeback_data;
    
    //MEM/WB reg
    logic [31:0] memwb_mem_data, memwb_ex_data;
    logic [4:0] memwb_rd;
    logic [31:0] wb_data;
    logic memwb_mem_to_reg, memwb_wr_en;
    
    logic [31:0] forwarded_rs1_data, forwarded_rs2_data;
    logic uses_rs1, uses_rs2, load_stall;
    
        
    logic branch_taken, jal, jalr, lui, auipc;
    prog_counter pc_dut(
        .clk(clk),
        .rst(rst),
        .pc(pc),
        .immediate(immediate),
        .branch_taken(branch_taken),
        .jal(jal),
        .jalr(jalr),
        .rd_data1(rd_data1),
        .load_stall(load_stall)
    );

    always_ff @(posedge clk) begin
        if(rst) begin
            ifid_instr <= 32'h00000013;     //NOP machine code; addi x0, x0, 0
            ifid_pc <= 32'b0;
        end
        else if(!load_stall) begin
            ifid_instr <= instr;
            ifid_pc <= pc;
        end
    end    
    
    always_ff @(posedge clk) begin
        if (rst || load_stall) begin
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
        end else begin
            idex_pc <= ifid_pc;
            idex_rs1_data <= rd_data1;
            idex_rs2_data <= rd_data2;
            idex_imm <= immediate;
            idex_rs1 <= ifid_instr[19:15];
            idex_rs2 <= ifid_instr[24:20];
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
        end
    end
    
    always_ff @(posedge clk) begin
        if(rst) begin
            exmem_alu_result <= 32'b0;
            exmem_store_data <= 32'b0;
            exmem_rd <= 5'b0;
            {exmem_wr_en, exmem_mem_wr_en, exmem_mem_to_reg} <= 3'b0;
            exmem_load_unsigned <= 1'b0;
            exmem_mem_size <= 2'b10;
            exmem_writeback_data <= 32'b0;
        end
        else begin
            exmem_alu_result <= alu_result;
            exmem_store_data <= forwarded_rs2_data;
            exmem_rd <= idex_rd;
            {exmem_wr_en, exmem_mem_wr_en, exmem_mem_to_reg} <= {idex_wr_en, idex_mem_wr_en, idex_mem_to_reg};
            exmem_load_unsigned <= idex_load_unsigned;
            exmem_mem_size <= idex_mem_size;
            exmem_writeback_data <= ex_writeback_data;
        end
    end
    
    always_ff @(posedge clk) begin
        if(rst) begin
            memwb_mem_data <= 32'b0;
            memwb_ex_data <= 32'b0;
            memwb_rd <= 5'b0;
            {memwb_wr_en, memwb_mem_to_reg} <= 2'b0;
        end
        else begin
            memwb_mem_data <= mem_rd_data;
            memwb_ex_data <= exmem_writeback_data;
            memwb_rd <= exmem_rd;
            {memwb_wr_en, memwb_mem_to_reg} <= {exmem_wr_en, exmem_mem_to_reg};
        end
    end
    
    always_comb begin
        forwarded_rs1_data = idex_rs1_data;
        forwarded_rs2_data = idex_rs2_data;
        
        if(exmem_wr_en && !exmem_mem_to_reg && exmem_rd !=5'b0) begin
            if(exmem_rd == idex_rs1)
                forwarded_rs1_data = exmem_writeback_data;
            if(exmem_rd == idex_rs2)
                forwarded_rs2_data = exmem_writeback_data;
        end
        
        if(memwb_wr_en && memwb_rd != 5'b0) begin
            if(memwb_rd == idex_rs1 && !(exmem_wr_en && !exmem_mem_to_reg && exmem_rd == idex_rs1))
                forwarded_rs1_data = wb_data;
            if(memwb_rd == idex_rs2 && !(exmem_wr_en && !exmem_mem_to_reg && exmem_rd == idex_rs2))
                forwarded_rs2_data = wb_data;
        end
    end
    
    assign wb_data = memwb_mem_to_reg ? memwb_mem_data : memwb_ex_data;
    
    instr_mem instr_mem_dut(
        .pc(pc),
        .instr(instr)
    );
     
    assign ex_writeback_data = idex_lui ? idex_imm : idex_auipc ? idex_pc + idex_imm : (idex_jal || idex_jalr) ? idex_pc + 32'd4 : alu_result;
    
    instr_decoder decoder_dut(
        .instr(ifid_instr),
        .wr_en(wr_en),
        .use_imm(use_imm),
        .alu_op(alu_op),
        .mem_wr_en(mem_wr_en),
        .mem_to_reg(mem_to_reg),
        .rd_data1(rd_data1),
        .rd_data2(rd_data2),
        .branch_taken(branch_taken),
        .jal(jal),
        .jalr(jalr),
        .lui(lui),
        .auipc(auipc),
        .load_unsigned(load_unsigned),
        .mem_size(mem_size),
        .uses_rs1(uses_rs1),
        .uses_rs2(uses_rs2)
    );
    
    logic [4:0] ifid_rs1, ifid_rs2;
    
    assign ifid_rs1 = ifid_instr[19:15];
    assign ifid_rs2 = ifid_instr[24:20];
    
    assign load_stall = idex_mem_to_reg && (idex_rd != 5'b0) && ((uses_rs1 && idex_rd == ifid_rs1) || (uses_rs2 && idex_rd == ifid_rs2));
    
    imm_gen imm_gen_dut(
        .instr(ifid_instr),
        .immediate(immediate)
    );

    reg_file reg_file_dut(
        .clk(clk),
        .rst(rst),
        .wr_en(memwb_wr_en),
        .rd_addr1(ifid_instr[19:15]),
        .rd_addr2(ifid_instr[24:20]),
        .wr_addr(memwb_rd),
        .wr_data(wb_data),
        .rd_data1(rd_data1),
        .rd_data2(rd_data2)
    );

    assign operand_b = idex_use_imm ? idex_imm : forwarded_rs2_data;

    ALU alu_dut(
        .operand_a(forwarded_rs1_data),
        .operand_b(operand_b),
        .alu_op(idex_alu_op),
        .result(alu_result)
    );
    
    data_memory data_memory_dut(
        .clk(clk),
        .wr_en(exmem_mem_wr_en),   
        .address(exmem_alu_result),
        .wr_data(exmem_store_data),
        .rd_data(mem_rd_data),
        .load_unsigned(exmem_load_unsigned),
        .mem_size(exmem_mem_size)
    );
endmodule