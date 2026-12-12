module instr_decoder
    import alu_pkg::*;
    (
    input logic [31:0] instr,
    input logic [31:0] rd_data1, rd_data2,  //used for branching
    output logic wr_en, use_imm, 
    output alu_op_t alu_op,
    output logic mem_wr_en, mem_to_reg,
    output logic branch_taken, jal, jalr, lui, auipc,   //
    output logic load_unsigned,
    output logic [1:0] mem_size,     //00-byte 01-HW 10-W
    output logic uses_rs1, uses_rs2     //for stalling pipeline
    );
    
    /*typedef enum logic [3:0] {
    ALU_ADD, ALU_SUB, ALU_AND, ALU_OR, ALU_XOR,
    ALU_SLL, ALU_SRL, ALU_SRA, ALU_SLT, ALU_SLTU
    } alu_op_t;
    */

    logic [6:0] opcode;
    logic [6:0] funct7;
    logic [2:0] funct3; 
    
    assign opcode = instr[6:0];
    assign funct3 = instr[14:12];
    assign funct7 = instr[31:25];
    
    always_comb begin
        load_unsigned = 1'b0;
        mem_size = 2'b10;
        {wr_en, use_imm, mem_wr_en, mem_to_reg} = 4'b0000;
        alu_op = ALU_ADD;
        branch_taken = 1'b0;
        {jal, jalr} = 2'b00;
        {lui, auipc} = 2'b00;
        {uses_rs1, uses_rs2} = 2'b00;   //for load stalls
        case(opcode)
            7'b0110011: begin       // R group instructions
                wr_en = 1;
                {uses_rs1, uses_rs2} = 2'b11;
                case({funct7,funct3}) 
                    10'b0000000_000: alu_op = ALU_ADD;
                    10'b0100000_000: alu_op = ALU_SUB;
                    10'b0000000_001: alu_op = ALU_SLL;
                    10'b0000000_010: alu_op = ALU_SLT;
                    10'b0000000_011: alu_op = ALU_SLTU;
                    10'b0000000_100: alu_op = ALU_XOR;
                    10'b0000000_101: alu_op = ALU_SRL;
                    10'b0100000_101: alu_op = ALU_SRA;
                    10'b0000000_110: alu_op = ALU_OR;
                    10'b0000000_111: alu_op = ALU_AND;
                    default: {wr_en, uses_rs1, uses_rs2} = 3'b0;
                endcase
            end
            7'b0010011: begin       // I group instructions
                {wr_en, use_imm} = 2'b11;
                uses_rs1 = 1'b1;
                case(funct3)
                    3'b000: alu_op = ALU_ADD;
                    3'b010: alu_op = ALU_SLT;
                    3'b011: alu_op = ALU_SLTU;
                    3'b100: alu_op = ALU_XOR;
                    3'b110: alu_op = ALU_OR;
                    3'b111: alu_op = ALU_AND;
                    3'b001: begin
                        case(funct7)
                            7'b0000000: alu_op = ALU_SLL;
                            default: {wr_en, uses_rs1} = 2'b0;
                        endcase
                    end
                    3'b101: begin
                        case(funct7)
                            7'b0000000: alu_op = ALU_SRL;
                            7'b0100000: alu_op = ALU_SRA;
                            default: {uses_rs1, wr_en} = 2'b0;
                        endcase
                    end
                    default: {uses_rs1, wr_en} = 2'b0;
                endcase
            end
            7'b0000011: begin       //Loads
                uses_rs1 = 1'b1;
                case(funct3)
                    3'b010: begin       //LW
                        {wr_en, use_imm, mem_to_reg} = 3'b111;
                        mem_size = 2'b10;
                        mem_wr_en = 1'b0;
                        alu_op = ALU_ADD;
                    end
                    3'b000: begin       //LB
                        {wr_en, use_imm, mem_to_reg} = 3'b111;
                        mem_size = 2'b00;
                        mem_wr_en = 1'b0;
                        alu_op = ALU_ADD;
                    end
                    3'b001: begin       //LH
                        {wr_en, use_imm, mem_to_reg} = 3'b111;
                        mem_size = 2'b01;
                        mem_wr_en = 1'b0;
                        alu_op = ALU_ADD;
                    end
                    3'b100: begin       //LBU
                        {wr_en, use_imm, mem_to_reg} = 3'b111;
                        mem_size = 2'b00;
                        load_unsigned = 1'b1;
                        mem_wr_en = 1'b0;
                        alu_op = ALU_ADD;
                    end
                    3'b101: begin       //LHU
                        {wr_en, use_imm, mem_to_reg} = 3'b111;
                        mem_size = 2'b01;
                        load_unsigned = 1'b1;
                        mem_wr_en = 1'b0;
                        alu_op = ALU_ADD;
                    end
                    default: begin
                        mem_size = 2'b10;
                        load_unsigned = 1'b0;
                        {uses_rs1, uses_rs2} = 2'b0;
                    end
                endcase
            end
            7'b0100011: begin       //Stores
                {uses_rs1, uses_rs2} = 2'b11;
                case(funct3)
                    3'b010: begin       //SW
                        {use_imm, mem_wr_en} = 2'b11;
                        {wr_en, mem_to_reg} = 2'b0;
                        mem_size = 2'b10;
                        alu_op = ALU_ADD;
                    end
                    3'b000: begin       //SB
                        {use_imm, mem_wr_en} = 2'b11;
                        {wr_en, mem_to_reg} = 2'b0;
                        mem_size = 2'b00;
                        alu_op = ALU_ADD;
                    end
                    3'b001: begin       //SH
                        {use_imm, mem_wr_en} = 2'b11;
                        {wr_en, mem_to_reg} = 2'b0;
                        mem_size = 2'b01;
                        alu_op = ALU_ADD;
                    end
                    default: begin
                        mem_size = 2'b10;
                        {uses_rs1, uses_rs2} = 2'b0;
                    end
                endcase
            end
            7'b1100011: begin       //branches
                {wr_en, mem_wr_en} = 2'b00;
                {uses_rs1, uses_rs2} = 2'b11;
                case(funct3)
                    3'b000: branch_taken = (rd_data1 == rd_data2) ? 1'b1 : 1'b0;    //BEQ
                    3'b001: branch_taken = (rd_data1 != rd_data2) ? 1'b1 : 1'b0;    //BNE
                    3'b100: branch_taken = ($signed(rd_data1) < $signed(rd_data2)) ? 1'b1 : 1'b0;   //BLT
                    3'b101: branch_taken = ($signed(rd_data1) >= $signed(rd_data2)) ? 1'b1 : 1'b0;  //BGE
                    3'b110: branch_taken = (rd_data1 < rd_data2) ? 1'b1 : 1'b0;     //BLTU
                    3'b111: branch_taken = (rd_data1 >= rd_data2) ? 1'b1 : 1'b0;    //BGEU
                    default: begin 
                        branch_taken = 1'b0;
                        {uses_rs1, uses_rs2} = 2'b0;
                    end
                endcase
            end
            7'b1101111: begin       //JAL
                wr_en = 1'b1;
                jal = 1'b1;
            end
            7'b1100111: begin       //JALR
                if(funct3 == 3'b000) begin
                    {wr_en, jalr} = 2'b11;
                    uses_rs1 = 1'b1;
                end
            end
            7'b0110111: begin       //LUI
                {wr_en, lui} = 2'b11;
            end
            7'b0010111: begin       //AUIPC
                {wr_en, auipc} = 2'b11;
            end
        endcase
    end
endmodule
