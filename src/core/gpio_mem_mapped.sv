module gpio(
    input logic clk, rst,
    input logic wr_en,
    input logic [31:0] address, wr_data, 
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
            case(address)
                GPIO_DIR_ADDR: DIR_reg <= wr_data;
                GPIO_OUT_ADDR: OUT_reg <= wr_data;
                default: ;
            endcase
        end
    end
    
    always_comb begin
        case(address) 
            GPIO_DIR_ADDR: rd_data = DIR_reg;
            GPIO_OUT_ADDR: rd_data = OUT_reg;
            GPIO_IN_ADDR: rd_data = gpio_pin;
            default: rd_data = 32'b0;
        endcase
    end
    
    for(genvar i=0; i<32; i++) begin
        assign gpio_pin[i] = DIR_reg[i] ? OUT_reg[i] : 1'bz; 
    end
endmodule