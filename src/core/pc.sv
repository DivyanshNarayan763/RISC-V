module prog_counter(
    input logic clk, rst, branch_taken, jal, jalr,
    input logic [31:0] immediate, rd_data1,
    input logic load_stall,
    output logic [31:0] pc
    );
    always_ff@(posedge clk) begin
        if(rst) 
            pc <= 32'b0;
        else if(load_stall)
            pc <= pc;            
        else if(branch_taken || jal)
            pc <= pc + immediate;
        else if(jalr)
            pc <= (rd_data1 + immediate) & 32'hffff_fffe;
        else
            pc <= pc+4;
    end
endmodule
