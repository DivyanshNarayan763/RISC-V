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
    logic [31:0] writeback_data;
    logic load_unsigned;
    logic [1:0] mem_size;
    
    logic branch_taken, jal, jalr, lui, auipc;
    prog_counter pc_dut(
        .clk(clk),
        .rst(rst),
        .pc(pc),
        .immediate(immediate),
        .branch_taken(branch_taken),
        .jal(jal),
        .jalr(jalr),
        .rd_data1(rd_data1)
    );
    
    logic [31:0] fetched_instr;
    logic [31:0] ifid_instr, ifid_pc;
    
    logic [31:0] idex_pc, idex_rs1_data, idex_rs2_data, idex_imm;
    logic [4:0] idex_rs1, idex_rs2, idex_rd;
    logic idex_wr_en, idex_use_imm, idex_mem_wr_en, idex_mem_to_reg;
    logic idex_load_unsigned, idex_jal, idex_jalr, idex_lui, idex_auipc;
    logic [1:0] idex_mem_size;
    alu_op_t idex_alu_op;

    always_ff @(posedge clk) begin
        if (rst) begin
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
    
    instr_mem instr_mem_dut(
        .pc(pc),
        .instr(instr)
    );
    
    always_ff @(posedge clk) begin
        if(rst) begin
            ifid_instr <= 32'h00000013;     //NOP machine code; addi x0, x0, 0
            ifid_pc <= 32'b0;
        end
        else begin
            ifid_instr <= instr;
            ifid_pc <= pc;
        end
    end
     
    assign writeback_data = lui ? immediate : auipc ? pc+immediate : (jal || jalr) ? pc + 32'd4 : mem_to_reg ? mem_rd_data : alu_result;
    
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
        .mem_size(mem_size)
    );
    
    imm_gen imm_gen_dut(
        .instr(ifid_instr),
        .immediate(immediate)
    );

    reg_file reg_file_dut(
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_addr1(ifid_instr[19:15]),
        .rd_addr2(ifid_instr[24:20]),
        .wr_addr(instr[11:7]),
        .wr_data(writeback_data),
        .rd_data1(rd_data1),
        .rd_data2(rd_data2)
    );

    assign operand_b = idex_use_imm ? idex_imm : idex_rs_data2;

    ALU alu_dut(
        .operand_a(idex_rs_data1),
        .operand_b(operand_b),
        .alu_op(idex_alu_op),
        .result(alu_result)
    );
    
    data_memory data_memory_dut(
        .clk(clk),
        .wr_en(mem_wr_en),   
        .address(alu_result),
        .wr_data(rd_data2),
        .rd_data(mem_rd_data),
        .load_unsigned(load_unsigned),
        .mem_size(mem_size)
    );
endmodule