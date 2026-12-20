module tb_gpio;
    logic clk = 1'b0;
    logic rst = 1'b1;
    logic [31:0] instr;
    tri [31:0] gpio_pin;

    bit saw_dir_read = 0;
    bit saw_out_read = 0;
    bit saw_in_read = 0;

    //Pin 1 represents an externally driven input; other pins are released.
    assign gpio_pin[1] = 1'b1;

    core_top dut(
        .clk(clk),
        .rst(rst),
        .gpio_pin(gpio_pin),
        .instr(instr)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if(!rst && dut.memwb_wr_en) begin
            case(dut.memwb_rd)
                5'd3: begin
                    if(dut.wb_data !== 32'd1)
                        $fatal(1, "DIR read: expected 1, got %h", dut.wb_data);
                    saw_dir_read = 1'b1;
                end
                5'd4: begin
                    if(dut.wb_data !== 32'd1)
                        $fatal(1, "OUT read: expected 1, got %h", dut.wb_data);
                    saw_out_read = 1'b1;
                end
                5'd5: begin
                    if(dut.wb_data[1:0] !== 2'b11)
                        $fatal(1, "IN read: expected pins 1:0 high, got %h",
                               dut.wb_data);
                    saw_in_read = 1'b1;
                end
            endcase
        end
    end

    initial begin
        repeat(2) @(negedge clk);
        rst = 1'b0;

        repeat(60) @(negedge clk);

        if(!saw_dir_read || !saw_out_read || !saw_in_read)
            $fatal(1, "Missing GPIO reads: DIR=%b OUT=%b IN=%b",
                   saw_dir_read, saw_out_read, saw_in_read);

        if(gpio_pin[0] !== 1'b1)
            $fatal(1, "GPIO pin 0 was not driven high");

        $display("PASS: GPIO DIR/OUT writes, register reads, and physical pin input");
        $finish;
    end
endmodule