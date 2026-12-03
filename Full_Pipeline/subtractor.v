
module subtractor #(parameter WIDTH = 5)(
    input wire [WIDTH - 1:0] src, prev_dst,
    output wire [WIDTH:0] sub_result
    );

    wire [5:0] opperand_a, opperand_b;
    assign sub_result = {1'b0, prev_dst} + (~({1'b0, src})) + 2;

endmodule