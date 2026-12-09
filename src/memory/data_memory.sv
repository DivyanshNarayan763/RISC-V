module data_memory(
    input logic clk, wr_en, 
    input logic [31:0]address, wr_data, 
    output logic [31:0] rd_data
    );
    
    logic [31:0] data_mem [255:0];
    
    always_ff@(posedge clk) begin
        if(wr_en) data_mem[address[9:2]] <= wr_data;
    end
    
    assign rd_data = data_mem[address[9:2]];
    
endmodule
