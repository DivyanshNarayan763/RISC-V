module data_memory(
    input logic clk, wr_en, 
    input logic [31:0]address, wr_data, 
    input logic load_unsigned,
    input logic [1:0] mem_size,
    output logic [31:0] rd_data
    );
    
    logic [31:0] data_mem [255:0];
    
    always_ff@(posedge clk) begin
        //if(wr_en) data_mem[address[9:2]] <= wr_data;
        if(wr_en) begin
            case(mem_size)
                2'b00: begin    //SB
                    case(address[1:0])
                        2'b00: data_mem[address[9:2]][7:0] <= wr_data[7:0];
                        2'b01: data_mem[address[9:2]][15:8] <= wr_data[7:0];
                        2'b10: data_mem[address[9:2]][23:16] <= wr_data[7:0];
                        2'b11: data_mem[address[9:2]][31:24] <= wr_data[7:0];
                    endcase
                end
                2'b01: begin    //SH
                    if(!address[0]) begin
                        case(address[1])
                            1'b0: data_mem[address[9:2]][15:0] <= wr_data[15:0];
                            1'b1: data_mem[address[9:2]][31:16] <= wr_data[15:0];
                        endcase
                    end
                end
                2'b10: begin    //SW
                    if(!address[1:0]) begin
                        data_mem[address[9:2]] <= wr_data;
                    end
                end
            endcase
        end
    end
    
    //assign rd_data = data_mem[address[9:2]];
    always_comb begin
        rd_data = 32'b0;
        case({load_unsigned, mem_size})
            3'b0_00: begin      //LB
                case(address[1:0])
                    2'b00: rd_data = {{24{data_mem[address[9:2]][7]}}, data_mem[address[9:2]][7:0]};    //loading 0th byte
                    2'b01: rd_data = {{24{data_mem[address[9:2]][15]}}, data_mem[address[9:2]][15:8]};  //loading 1st byte
                    2'b10: rd_data = {{24{data_mem[address[9:2]][23]}}, data_mem[address[9:2]][23:16]}; //loading 2nd byte
                    2'b11: rd_data = {{24{data_mem[address[9:2]][31]}}, data_mem[address[9:2]][31:24]}; //loading 3rd byte
                endcase
            end
            3'b1_00: begin      //LBU
                case(address[1:0])
                    2'b00: rd_data = {{24{1'b0}}, data_mem[address[9:2]][7:0]};    //loading 0th byte
                    2'b01: rd_data = {{24{1'b0}}, data_mem[address[9:2]][15:8]};  //loading 1st byte
                    2'b10: rd_data = {{24{1'b0}}, data_mem[address[9:2]][23:16]}; //loading 2nd byte
                    2'b11: rd_data = {{24{1'b0}}, data_mem[address[9:2]][31:24]}; //loading 3rd byte
                endcase
            end
            3'b0_01: begin      //LH
                if(!address[0]) begin
                    case(address[1])    
                        1'b0: rd_data = {{16{data_mem[address[9:2]][15]}}, data_mem[address[9:2]][15:0]};
                        1'b1: rd_data = {{16{data_mem[address[9:2]][31]}}, data_mem[address[9:2]][31:16]};
                    endcase
                end
            end
            3'b1_01: begin      //LHU
                if(!address[0]) begin
                    case(address[1])
                        1'b0: rd_data = {{16{1'b0}}, data_mem[address[9:2]][15:0]};
                        1'b1: rd_data = {{16{1'b0}}, data_mem[address[9:2]][31:16]};
                    endcase
                end
            end
            3'b0_10: begin      //LW
                if(!address[1:0]) begin
                    rd_data = data_mem[address[9:2]];
                end
            end  
        endcase
    end
endmodule
