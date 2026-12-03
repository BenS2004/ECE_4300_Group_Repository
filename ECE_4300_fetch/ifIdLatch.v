module ifIdLatch #(parameter WIDTH = 32)(
    input wire clk, rst, enable,
    input wire[WIDTH - 1:0] pc_in, instr_in,
    output reg[WIDTH - 1:0] pc_out, instr_out
);

    always @(posedge clk or posedge rst)begin
        if(enable != 0)begin
            pc_out <= pc_in;
            instr_out <= instr_in;
        end
        /*if(rst)begin
            pc_out = 32'h0;
            instr_out = 32'h0;
        end*/
    end

endmodule