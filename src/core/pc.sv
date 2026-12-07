module prog_counter(
    input logic clk, rst,
    output logic [31:0] pc
    );
    always_ff@(posedge clk) begin
        if(rst) 
            pc <= 32'b0;
        else
            pc <= pc + 4;
    end
endmodule
