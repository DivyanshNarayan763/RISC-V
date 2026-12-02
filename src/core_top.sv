module core_top(
    input logic clk, rst,
    output logic [31:0] instr
    );
    logic [31:0] pc;
    
    prog_counter pc_dut(
        .clk(clk),
        .rst(rst),
        .pc(pc)
    );
    
    instr_mem instr_mem_dut(
        .pc(pc),
        .instr(instr)
    );
    
    //reg_file reg_file_dut(
        
endmodule
