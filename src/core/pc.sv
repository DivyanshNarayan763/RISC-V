module prog_counter(
    input logic clk, rst, branch_taken,
    input logic [31:0] immediate,
    output logic [31:0] pc
    );
    always_ff@(posedge clk) begin
        if(rst) 
            pc <= 32'b0;
        else if(branch_taken)
            pc <= pc + immediate;
        else
            pc <= pc+4;
    end
endmodule
