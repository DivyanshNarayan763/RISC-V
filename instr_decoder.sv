module instr_decoder
    import alu_pkg::*;
    (
    input logic [31:0] instr,
    output logic wr_en, use_imm, 
    output alu_op_t alu_op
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
        {wr_en, use_imm} = 2'b0;
        alu_op = ALU_ADD;
        case(opcode)
            7'b0110011: begin
                wr_en = 1;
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
                    default: wr_en = 0;
                endcase
            end
        endcase
    end
endmodule
