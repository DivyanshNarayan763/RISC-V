module instr_mem(
    input logic [31:0] pc,
    output logic [31:0] instr
    );
    logic [31:0] mem [0:255];
    
    initial begin
        $readmemh("program_wb_id.mem", mem);
    end
    
    assign instr = mem[pc[9:2]];     //right shift twice for multiples of 4, only 8 bits required for 256 address space
endmodule
