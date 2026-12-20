module gpio(
    input logic clk, rst,
    input logic wr_en,
    input logic [31:0] address, wr_data, 
    input logic load_unsigned,
    input logic [1:0] mem_size,
    output logic [31:0] rd_data,    //read
    inout wire [31:0] gpio_pin
    );
    
    logic [31:0] DIR_reg, OUT_reg;   //direction and write registers
    
    localparam logic [31:0] GPIO_DIR_ADDR = 32'h4000_0000;
    localparam logic [31:0] GPIO_OUT_ADDR = 32'h4000_0004;
    localparam logic [31:0] GPIO_IN_ADDR = 32'h4000_0008;
    
    always_ff @(posedge clk) begin
        if(rst) begin
            DIR_reg <= 32'b0;
            OUT_reg <= 32'b0;
        end
        else if(wr_en) begin
            case({address[31:2], 2'b00})
                GPIO_DIR_ADDR: begin
                    case(mem_size)
                        2'b00: begin    //SB
                            case(address[1:0])
                                2'b00: DIR_reg[7:0] <= wr_data[7:0];
                                2'b01: DIR_reg[15:8] <= wr_data[7:0];
                                2'b10: DIR_reg[23:16] <= wr_data[7:0];
                                2'b11: DIR_reg[31:24] <= wr_data[7:0];
                                default: ;
                            endcase
                        end
                        2'b01: begin    //SH
                            if(!address[0]) begin
                                case(address[1])
                                    1'b0: DIR_reg[15:0] <= wr_data[15:0];
                                    1'b1: DIR_reg[31:16] <= wr_data[15:0];
                                    default: ;
                                endcase
                            end
                        end
                        2'b10: begin    //SW
                            if(!address[1:0])
                                DIR_reg <= wr_data;
                        end
                    endcase
                end
                GPIO_OUT_ADDR: begin
                    case(mem_size)
                        2'b00: begin
                            case(address[1:0])
                                2'b00: OUT_reg[7:0] <= wr_data[7:0];
                                2'b01: OUT_reg[15:8] <= wr_data[7:0];
                                2'b10: OUT_reg[23:16] <= wr_data[7:0];
                                2'b11: OUT_reg[31:24] <= wr_data[7:0];
                                default: ;
                            endcase
                        end
                        2'b01: begin
                            if(!address[0]) begin
                                case(address[1])
                                    1'b0: OUT_reg[15:0] <= wr_data[15:0];
                                    1'b1: OUT_reg[31:16] <= wr_data[15:0];
                                    default: ;
                                endcase
                            end
                        end
                        2'b10: begin
                            if(!address[1:0]) 
                                OUT_reg <= wr_data;
                        end
                    endcase
                end
                default: ;
            endcase
        end
    end
    
    logic [31:0] selected_word;
    always_comb begin
        case({address[31:2], 2'b00}) 
            GPIO_DIR_ADDR: selected_word = DIR_reg;
            GPIO_OUT_ADDR: selected_word = OUT_reg;
            GPIO_IN_ADDR: selected_word = gpio_pin;
            default: selected_word = 32'b0;
        endcase
    end
    
    always_comb begin
        rd_data = 32'b0;
    
        case({load_unsigned, mem_size})
            3'b0_00: begin    //LB
                case(address[1:0])
                    2'b00: rd_data = {{24{selected_word[7]}},  selected_word[7:0]};
                    2'b01: rd_data = {{24{selected_word[15]}}, selected_word[15:8]};
                    2'b10: rd_data = {{24{selected_word[23]}}, selected_word[23:16]};
                    2'b11: rd_data = {{24{selected_word[31]}}, selected_word[31:24]};
                endcase
            end
    
            3'b1_00: begin    //LBU
                case(address[1:0])
                    2'b00: rd_data = {24'b0, selected_word[7:0]};
                    2'b01: rd_data = {24'b0, selected_word[15:8]};
                    2'b10: rd_data = {24'b0, selected_word[23:16]};
                    2'b11: rd_data = {24'b0, selected_word[31:24]};
                endcase
            end
    
            3'b0_01: begin    //LH
                if(!address[0]) begin
                    case(address[1])
                        1'b0: rd_data = {{16{selected_word[15]}}, selected_word[15:0]};
                        1'b1: rd_data = {{16{selected_word[31]}}, selected_word[31:16]};
                    endcase
                end
            end
    
            3'b1_01: begin    //LHU
                if(!address[0]) begin
                    case(address[1])
                        1'b0: rd_data = {16'b0, selected_word[15:0]};
                        1'b1: rd_data = {16'b0, selected_word[31:16]};
                    endcase
                end
            end
    
            3'b0_10: begin    //LW
                if(address[1:0] == 2'b00)
                    rd_data = selected_word;
            end
        endcase
    end
    
    for(genvar i=0; i<32; i++) begin
        assign gpio_pin[i] = DIR_reg[i] ? OUT_reg[i] : 1'bz; 
    end
endmodule