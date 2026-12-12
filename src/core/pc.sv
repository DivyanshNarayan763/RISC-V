module prog_counter(
    input logic clk, rst, //branch_taken, jal, jalr, redundant after pipelining
    //input logic [31:0] immediate, rd_data1,   //redundant after pipelining
    input logic load_stall,
    input logic ex_redirect,    //flag for branch in EX stage
    input logic [31:0] ex_target,   //new PC due to branch
    output logic [31:0] pc
    );
    always_ff@(posedge clk) begin
        if(rst) 
            pc <= 32'b0;            
        else if(ex_redirect) 
            pc <= ex_target;
        else if(load_stall)
            pc <= pc;
        else
            pc <= pc+4;
    end
endmodule
