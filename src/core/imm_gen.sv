module imm_gen(
    input logic [31:0] instr,
    output logic [31:0] immediate
    );
    logic [6:0] opcode;
    assign opcode = instr[6:0];
    
    always_comb begin
        case(opcode)
            7'b0010011, 7'b0000011, 7'b1100111: immediate = {{20{instr[31]}}, instr[31:20]};    //I-type, Loads, JALR
            7'b0100011: immediate = {{20{instr[31]}}, instr[31:25], instr[11:7]};   //S-type (stores)
            7'b1100011: immediate = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};   //B-type (branch)
            7'b0110111, 7'b0010111: immediate = {instr[31:12], 12'b0};      //U-type
            7'b1101111: immediate = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};     //J-type
            default: immediate = 32'b0;
        endcase
    end
endmodule
