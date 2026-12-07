module ALU import alu_pkg::*; (
    input logic [31:0]operand_a, operand_b,
    input alu_op_t alu_op,
    output logic [31:0] result
    );
    
    always_comb begin
        case(alu_op)
            ALU_ADD: result = operand_a + operand_b;
            ALU_SUB: result = operand_a - operand_b;
            ALU_AND: result = operand_a & operand_b;
            ALU_OR : result = operand_a | operand_b;
            ALU_XOR: result = operand_a ^ operand_b;
            ALU_SLL: result = operand_a << operand_b[4:0];
            ALU_SRL: result = operand_a >> operand_b[4:0];
            ALU_SRA: result = $signed(operand_a) >>> operand_b[4:0];
            ALU_SLT: result = ($signed(operand_a) < $signed(operand_b)) ? 32'd1 : 32'b0;
            ALU_SLTU: result = (operand_a < operand_b) ? 32'd1 : 32'b0;
            default: result = 32'b0;
        endcase
    end
endmodule

 /*typedef enum logic [3:0] {
    ALU_ADD, ALU_SUB, ALU_AND, ALU_OR, ALU_XOR,
    ALU_SLL, ALU_SRL, ALU_SRA, ALU_SLT, ALU_SLTU
    } alu_op_t;
    */