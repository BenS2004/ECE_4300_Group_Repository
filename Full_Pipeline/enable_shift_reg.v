
module enable_shift_reg(
    input wire trigger, clk,
    output reg [1:0] latch_val
);

    initial begin
        latch_val = 2'b00;
    end
    
    always @(*) begin
        if(trigger == 1'b1 && latch_val == 2'b00)begin
            latch_val = 2'b01;
        end
    end

    always @(posedge clk)begin
        latch_val = latch_val << 1;
    end

endmodule