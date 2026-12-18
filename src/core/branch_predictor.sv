module branch_predictor(
    input logic clk, rst, 
    input logic [31:0] IF_pc,
    input logic update, actual_taken,
    input logic [31:0] ex_pc,   //PC from EX stage to update counter
    output logic predict_taken
    );
    
    logic [3:0] fetch_index, update_index;   //4 bits for 16 possible branches to go through the predictor
    logic [15:0] prediction;
    
    assign fetch_index = IF_pc[5:2];
    assign update_index = ex_pc [5:2];
    
    for(genvar i=0; i<16; i++) begin: gen_counters
        counter_2bit_sat counter_dut(
            .clk(clk),
            .rst(rst),
            .update(update && (update_index==i)),
            .actual_taken(actual_taken),
            .predict_taken(prediction[i])
        );
    end
    
    assign predict_taken = prediction[fetch_index];
endmodule