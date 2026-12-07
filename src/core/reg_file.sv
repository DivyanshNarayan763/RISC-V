module reg_file(
    input logic clk, rst, wr_en,
    input logic [4:0] rd_addr1, rd_addr2, wr_addr,
    input logic [31:0] wr_data,
    output logic [31:0] rd_data1, rd_data2
    );
    logic [31:0] mem [31:0];
    always_ff@(posedge clk) begin
        if(rst) begin
            for(int i=0; i<32; i++) begin
                mem[i] <= 32'b0;
            end
       end
       else if(wr_en && wr_addr!=5'b0)
            mem[wr_addr] <= wr_data;
    end   
    assign rd_data1 = (rd_addr1 == 5'b0) ? 32'b0: mem[rd_addr1];
    assign rd_data2 = (rd_addr2 == 5'b0) ? 32'b0: mem[rd_addr2];
endmodule
