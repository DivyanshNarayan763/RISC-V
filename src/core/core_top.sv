module core_top(
    input logic clk, rst,
    output logic [31:0] instr
);
    import alu_pkg::*;

    logic [31:0] pc;
    logic [31:0] rd_data1, rd_data2;
    logic [31:0] immediate, operand_b, alu_result;
    logic wr_en, use_imm;
    alu_op_t alu_op;

    prog_counter pc_dut(
        .clk(clk),
        .rst(rst),
        .pc(pc)
    );

    instr_mem instr_mem_dut(
        .pc(pc),
        .instr(instr)
    );

    instr_decoder decoder_dut(
        .instr(instr),
        .wr_en(wr_en),
        .use_imm(use_imm),
        .alu_op(alu_op)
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
        .wr_data(alu_result),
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
endmodule