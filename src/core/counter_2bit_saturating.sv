module counter_2bit_sat(
    input logic clk, rst, update, actual_taken,
    output logic predict_taken
    );
    
    typedef enum logic [1:0]{
        STRONGLY_NOT_TAKEN,
        WEAKLY_NOT_TAKEN,
        WEAKLY_TAKEN,
        STRONGLY_TAKEN
    } predictor_state_t;
    
    predictor_state_t predictor_state, next_state;
    
    always_comb begin
        next_state = predictor_state;
        case(predictor_state)
            STRONGLY_NOT_TAKEN: begin
                next_state = actual_taken ? WEAKLY_NOT_TAKEN : STRONGLY_NOT_TAKEN;
            end
            WEAKLY_NOT_TAKEN: begin
                next_state = actual_taken ? WEAKLY_TAKEN : STRONGLY_NOT_TAKEN;
            end
            WEAKLY_TAKEN: begin
                next_state = actual_taken ? STRONGLY_TAKEN : WEAKLY_NOT_TAKEN;
            end
            STRONGLY_TAKEN: begin
                next_state = actual_taken ? STRONGLY_TAKEN : WEAKLY_TAKEN;
            end
        endcase
    end
    
    always_ff @(posedge clk) begin
        if(rst) begin
            predictor_state <= STRONGLY_NOT_TAKEN;
        end
        else begin
            if(update) begin
                predictor_state <= next_state;
            end
        end
    end
    
    assign predict_taken = (predictor_state == WEAKLY_TAKEN) || (predictor_state == STRONGLY_TAKEN);
endmodule