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

    instr_mem instr_mem_dut(
        .pc(pc),
        .instr(instr)
    );
    
    logic mem_wr_en, mem_to_reg;
    logic [31:0] writeback_data;
    logic load_unsigned;
    logic [1:0] mem_size;
    
    assign writeback_data = lui ? immediate : auipc ? pc+immediate : (jal || jalr) ? pc + 32'd4 : mem_to_reg ? mem_rd_data : alu_result;
    
    instr_decoder decoder_dut(
        .instr(instr),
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
        .instr(instr),
        .immediate(immediate)
    );

    reg_file reg_file_dut(
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_addr1(instr[19:15]),
        .rd_addr2(instr[24:20]),
        .wr_addr(instr[11:7]),
        .wr_data(writeback_data),
        .rd_data1(rd_data1),
        .rd_data2(rd_data2)
    );

    assign operand_b = use_imm ? immediate : rd_data2;

    ALU alu_dut(
        .operand_a(rd_data1),
        .operand_b(operand_b),
        .alu_op(alu_op),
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